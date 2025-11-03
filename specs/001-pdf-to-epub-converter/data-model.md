# Data Model: PDF-to-EPUB Converter

**Date**: 2025-11-03
**Feature**: 001-pdf-to-epub-converter
**Phase**: Phase 1 - Design

## Overview

This document defines the key entities and data structures used throughout the PDF-to-EPUB conversion pipeline. Since this is a shell script tool with no database, these entities represent file system artifacts and in-memory state during script execution.

## Entity Definitions

### 1. PDF Input

**Purpose**: Represents the source PDF file to be converted

**Attributes**:
- `input_path` (string): Absolute or relative file path provided by user
- `filename` (string): Base filename without path (extracted via `basename`)
- `basename` (string): Filename without extension (for output naming)
- `file_size` (integer): Size in bytes (via `stat` or `du`)
- `exists` (boolean): Whether file exists at path (test via `[ -f "$input_path" ]`)
- `is_readable` (boolean): Whether user has read permissions
- `is_pdf` (boolean): Validated via `file` command MIME type check

**Shell Representation**:
```bash
INPUT_PDF="$1"                           # User-provided path
PDF_FILENAME=$(basename "$INPUT_PDF")     # Extract filename
PDF_BASENAME="${PDF_FILENAME%.pdf}"       # Remove .pdf extension
PDF_SIZE=$(stat -f%z "$INPUT_PDF" 2>/dev/null || stat -c%s "$INPUT_PDF")
```

**Validation Logic**:
```bash
if [[ ! -f "$INPUT_PDF" ]]; then
  echo "ERROR: File not found: $INPUT_PDF"
  exit 1
fi

if [[ ! -r "$INPUT_PDF" ]]; then
  echo "ERROR: File not readable: $INPUT_PDF"
  exit 1
fi

if ! file "$INPUT_PDF" | grep -q "PDF document"; then
  echo "ERROR: Not a valid PDF file: $INPUT_PDF"
  exit 1
fi
```

### 2. EPUB Package (Unpacked)

**Purpose**: Represents the directory structure of an unzipped EPUB file

**Attributes**:
- `work_dir` (string): Temporary directory path for unpacked EPUB
- `mimetype_file` (string): Path to mimetype file (must be first in ZIP)
- `meta_inf_dir` (string): Path to META-INF/ directory
- `container_xml` (string): Path to META-INF/container.xml
- `content_dir` (string): Path to content directory (OEBPS/ or varies by tool)
- `opf_file` (string): Path to content.opf (manifest file)
- `html_files` (array): List of HTML content file paths

**Directory Structure**:
```
$WORK_DIR/
├── mimetype                    # Fixed content: "application/epub+zip"
├── META-INF/
│   └── container.xml          # Points to content.opf location
└── OEBPS/                     # Content directory (name varies)
    ├── content.opf            # Manifest and metadata
    ├── toc.ncx                # Navigation (EPUB 2.x compat)
    ├── nav.xhtml              # Navigation (EPUB 3.x)
    ├── images/
    │   ├── cover.jpg
    │   ├── image001.png
    │   └── image002.png       # May be empty/placeholder
    └── text/
        ├── index.html
        ├── chapter001.html
        └── chapter002.html
```

**Shell Representation**:
```bash
WORK_DIR=$(mktemp -d)                                    # Temporary directory
CONTENT_DIR="$WORK_DIR/OEBPS"                           # Calibre default
OPF_FILE=$(find "$WORK_DIR" -name "content.opf" -print -quit)
HTML_FILES=$(find "$CONTENT_DIR" -name "*.html" -o -name "*.xhtml")
```

**Cleanup**:
```bash
if [[ "$KEEP_TEMP" != "true" ]]; then
  rm -rf "$WORK_DIR"
fi
```

### 3. Content Manifest (content.opf)

**Purpose**: XML file defining all resources in the EPUB package

**Structure**:
```xml
<?xml version="1.0" encoding="UTF-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0" unique-identifier="uuid_id">
  <metadata>
    <dc:title>Book Title</dc:title>
    <dc:creator>Author Name</dc:creator>
    <!-- ... more metadata ... -->
  </metadata>

  <manifest>
    <item id="cover" href="images/cover.jpg" media-type="image/jpeg"/>
    <item id="img001" href="images/image001.png" media-type="image/png"/>
    <item id="img002" href="images/image002.png" media-type="image/png"/>
    <item id="chapter001" href="text/chapter001.html" media-type="application/xhtml+xml"/>
    <!-- ... more items ... -->
  </manifest>

  <spine toc="ncx">
    <itemref idref="chapter001"/>
    <itemref idref="chapter002"/>
    <!-- ... more itemrefs ... -->
  </spine>
</package>
```

**Key XPath Queries**:
- Find all manifest items: `//manifest/item`
- Find image items: `//manifest/item[@media-type='image/png']`
- Find item by href: `//manifest/item[@href='images/empty.png']`

**Editing Operations**:
1. **Remove manifest item**: Delete `<item>` line matching href
2. **Validate XML**: Run `xmllint --noout content.opf` after editing

**Shell Pattern Matching**:
```bash
# Remove manifest entry for deleted PNG
sed -i.bak "/<item[^>]*href=\"images\/${PNG_NAME}\"[^>]*>/d" "$OPF_FILE"

# Verify XML is still valid
xmllint --noout "$OPF_FILE" 2>&1 || {
  echo "ERROR: content.opf malformed after edit"
  mv "$OPF_FILE.bak" "$OPF_FILE"  # Restore backup
  exit 3
}
```

### 4. Empty PNG File

**Purpose**: Represents a PNG image file identified as empty/placeholder for deletion

**Attributes**:
- `file_path` (string): Full path to PNG file
- `filename` (string): Just the filename (basename)
- `file_size` (integer): Size in bytes
- `is_empty` (boolean): True if size < threshold
- `manifest_id` (string): ID from content.opf manifest entry (if found)
- `referenced_in` (array): List of HTML files containing <img> references

**Detection Logic**:
```bash
THRESHOLD="${THRESHOLD:-100}"  # Default 100 bytes

# Find all PNG files below threshold
EMPTY_PNGS=$(find "$CONTENT_DIR" -name "*.png" -type f -size -${THRESHOLD}c)

for PNG_FILE in $EMPTY_PNGS; do
  # Verify it's actually a PNG (not corrupted file)
  if file "$PNG_FILE" | grep -q "PNG image data"; then
    PNG_NAME=$(basename "$PNG_FILE")
    echo "Found empty PNG: $PNG_NAME ($(stat -f%z "$PNG_FILE" 2>/dev/null || stat -c%s "$PNG_FILE") bytes)"

    # Track for deletion
    DELETED_PNGS+=("$PNG_NAME")
  fi
done
```

**Reference Search**:
```bash
# Find HTML files referencing this PNG
REFERENCING_FILES=$(grep -l "$PNG_NAME" "$CONTENT_DIR"/*.html 2>/dev/null)
```

### 5. Cleanup Report

**Purpose**: Summary of cleanup operations performed

**Attributes**:
- `images_deleted_count` (integer): Number of PNG files removed
- `images_deleted_list` (array): Filenames of deleted PNGs
- `manifest_entries_removed` (integer): Number of content.opf items removed
- `html_files_modified` (integer): Number of HTML files cleaned
- `original_epub_size` (integer): EPUB size before cleanup (bytes)
- `final_epub_size` (integer): EPUB size after cleanup (bytes)
- `size_reduction_bytes` (integer): Difference in bytes
- `size_reduction_percent` (float): Percentage reduction

**Shell Representation**:
```bash
IMAGES_DELETED=0
MANIFEST_ENTRIES_REMOVED=0
HTML_FILES_MODIFIED=0

# Track before repackaging
ORIGINAL_SIZE=$(stat -f%z "$INTERMEDIATE_EPUB" 2>/dev/null || stat -c%s "$INTERMEDIATE_EPUB")

# ... perform cleanup ...

# Calculate after repackaging
FINAL_SIZE=$(stat -f%z "$OUTPUT_EPUB" 2>/dev/null || stat -c%s "$OUTPUT_EPUB")
SIZE_REDUCTION=$((ORIGINAL_SIZE - FINAL_SIZE))
SIZE_REDUCTION_PCT=$(awk "BEGIN {printf \"%.1f\", ($SIZE_REDUCTION * 100.0) / $ORIGINAL_SIZE}")

echo "Cleanup complete:"
echo "  - Deleted $IMAGES_DELETED empty PNG files"
echo "  - Removed $MANIFEST_ENTRIES_REMOVED manifest entries"
echo "  - Cleaned $HTML_FILES_MODIFIED HTML files"
echo "  - Original size: $(numfmt --to=iec $ORIGINAL_SIZE)"
echo "  - Final size: $(numfmt --to=iec $FINAL_SIZE)"
echo "  - Saved: $(numfmt --to=iec $SIZE_REDUCTION) ($SIZE_REDUCTION_PCT%)"
```

## Data Flow

```
[PDF Input]
    ↓ (ebook-convert)
[Intermediate EPUB]
    ↓ (unzip)
[EPUB Package (Unpacked)]
    ↓ (find empty PNGs)
[Empty PNG Files] → [Delete]
    ↓ (update content.opf)
[Content Manifest] → [Remove entries]
    ↓ (grep -v references)
[HTML Files] → [Clean references]
    ↓ (zip -r)
[Final EPUB Package]
    ↓ (move to output)
[Cleanup Report]
```

## File System State Management

### Temporary Files

All intermediate files use `mktemp` for safe temporary storage:

```bash
WORK_DIR=$(mktemp -d -t pdf2epub.XXXXXX)
INTERMEDIATE_EPUB=$(mktemp -t intermediate.epub.XXXXXX)
```

### Cleanup on Exit

Use trap to ensure cleanup even on error:

```bash
cleanup() {
  if [[ "$KEEP_TEMP" != "true" ]]; then
    rm -rf "$WORK_DIR" "$INTERMEDIATE_EPUB"
  else
    echo "Temporary files kept at: $WORK_DIR"
  fi
}

trap cleanup EXIT INT TERM
```

### Output Organization

```bash
OUTPUT_DIR="${OUTPUT_DIR:-./epub}"
mkdir -p "$OUTPUT_DIR"

OUTPUT_EPUB="$OUTPUT_DIR/${PDF_BASENAME}.epub"

if [[ -f "$OUTPUT_EPUB" ]]; then
  read -p "File exists: $OUTPUT_EPUB. Overwrite? (y/n) " -n 1 -r
  echo
  if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    exit 0
  fi
fi
```

## Validation Rules

### Input Validation

1. PDF file must exist and be readable
2. PDF file must have valid PDF signature (via `file` command)
3. File size must be > 0 bytes

### EPUB Structure Validation

1. Unpacked EPUB must contain mimetype file
2. META-INF/container.xml must exist
3. content.opf must exist and be valid XML
4. If --validate specified, epubcheck must pass

### Cleanup Validation

1. After sed edits, content.opf must remain valid XML
2. All deleted PNG files must have corresponding manifest entries removed
3. All HTML files referencing deleted PNGs must be cleaned

## Error Handling

All entities include error states:

```bash
# Input validation errors
ERROR_FILE_NOT_FOUND=1
ERROR_INVALID_PDF=1

# Conversion errors
ERROR_CONVERSION_FAILED=2

# Cleanup errors
ERROR_CLEANUP_FAILED=3

# Validation errors
ERROR_VALIDATION_FAILED=4
```

Each error includes descriptive message before exit.
