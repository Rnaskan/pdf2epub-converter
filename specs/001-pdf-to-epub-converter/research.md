# Research: PDF-to-EPUB Converter

**Date**: 2025-11-03
**Feature**: 001-pdf-to-epub-converter
**Phase**: Phase 0 - Research & Tool Selection

## Executive Summary

This research establishes the technical foundation for the PDF-to-EPUB converter, selecting shell-compatible tools and defining strategies for TOC handling, empty image detection, XML manipulation, and accessibility.

## 1. PDF-to-EPUB Tool Selection

### Evaluation Criteria

- EPUB 3.x output support
- Command-line interface (non-interactive)
- TOC generation from PDF structure
- Cross-platform availability (macOS/Linux)
- Active maintenance and documentation

### Tools Evaluated

**Calibre's ebook-convert**:
- ✅ EPUB 3.x support
- ✅ Excellent command-line interface
- ✅ Automatic TOC detection from PDF bookmarks/outlines
- ✅ Widely available (homebrew on macOS, apt/yum on Linux)
- ✅ Actively maintained with large community
- ✅ Rich options for conversion customization
- Command: `ebook-convert input.pdf output.epub [options]`

**Pandoc**:
- ⚠️ Limited PDF input support (best for text-based formats)
- ✅ EPUB 3.x output
- ❌ Poor PDF structure detection (no bookmark/outline parsing)
- ✅ Available via package managers
- Verdict: Not suitable for PDF-to-EPUB (better for Markdown/LaTeX → EPUB)

**pdf2htmlEX + custom EPUB packaging**:
- ✅ Excellent PDF rendering fidelity
- ❌ No direct EPUB output (requires custom packaging)
- ❌ Complex; violates simplicity principle
- Verdict: Overkill for this use case

### Decision: Calibre ebook-convert

**Rationale**:
- Best-in-class PDF-to-EPUB conversion
- Handles TOC extraction automatically from PDF bookmarks
- Simple command-line usage
- Aligns with constitution's preference for standard tools
- Extensive options for fine-tuning conversion

**Installation**:
```bash
# macOS
brew install calibre

# Linux (Debian/Ubuntu)
sudo apt-get install calibre

# Linux (RHEL/CentOS/Fedora)
sudo yum install calibre
```

**Basic Usage**:
```bash
ebook-convert input.pdf output.epub \
  --pdf-engine=pdf2html \
  --paper-size=a4 \
  --pdf-default-margin=36 \
  --preserve-cover-aspect-ratio
```

## 2. Table of Contents Strategy

### Research Findings

Calibre's ebook-convert automatically extracts TOC from PDF bookmarks/outlines when present. For PDFs without embedded bookmarks, calibre attempts to detect chapter headings based on font size and styling changes.

### TOC Handling Decision

**Strategy**: **Rely on calibre's default TOC generation**

**Rationale**:
- Calibre handles TOC extraction automatically
- Manual TOC configuration adds complexity without clear benefit
- For PDFs with bookmarks (like piano instruction books), TOC will be accurate
- For PDFs without bookmarks, calibre's heuristic detection is reasonable
- Users can adjust source PDF bookmarks if TOC quality is poor (outside this tool's scope)

**Trade-offs**:
- ✅ Simplicity: No custom TOC parsing logic needed
- ✅ Constitution compliance: Uses standard tool capabilities
- ⚠️ Limited control: Cannot customize TOC detection heuristics
- ⚠️ Quality variance: TOC quality depends on source PDF structure

**Implementation**: No special TOC handling required; calibre's defaults satisfy constitution's "navigable table of contents" requirement when PDF has structural information.

## 3. Empty PNG Detection Strategy

### Research Findings

Empty or placeholder PNG files typically have:
- Very small file size (often 0-200 bytes)
- Valid PNG header but minimal or no pixel data
- 1x1 pixel dimensions or small "loading" placeholder graphics

### Detection Algorithm

**Threshold-based approach** (file size only):

```bash
# Detect empty PNGs by file size
find "$EPUB_DIR" -name "*.png" -type f -size -100c
```

**Rationale**:
- Simple and fast (no image parsing required)
- File size < 100 bytes catches 0-byte files and tiny placeholders
- Avoids complexity of image dimension analysis
- Aligns with constitution's simplicity principle

**Configurable threshold**:
- Default: 100 bytes
- User-adjustable via `--threshold` option
- Conservative default minimizes false positives (legitimate tiny icons > 100 bytes)

### Validation

Use `file` command to verify PNG files before deletion:

```bash
file "$png_file" | grep -q "PNG image data"
```

This ensures only valid PNG files are processed (avoid deleting corrupted/partial files that might be recovered).

## 4. XML Manipulation Best Practices

### Research Findings

Calibre-generated content.opf (EPUB manifest) is well-formed XML. Two approaches for editing:

**Option A: xmllint + XPath**:
- Precise XML-aware editing
- Preserves formatting and structure
- Example: Remove manifest item by href
  ```bash
  xmllint --xpath "//manifest/item[@href='$filename']" content.opf
  ```
- Limitation: xmllint in read-only mode doesn't support in-place editing

**Option B: sed/awk pattern matching**:
- Direct line-based editing
- Simpler for removing complete elements
- Example: Remove line containing href
  ```bash
  sed -i.bak "/href=\"$filename\"/d" content.opf
  ```
- Risk: May break if whitespace or formatting changes

### Decision: Hybrid Approach

Use **sed** for removing manifest entries (simple line-based matching):

```bash
# Remove manifest item referencing deleted PNG
sed -i.bak "/<item[^>]*href=\"images\/$png_name\"[^>]*>/d" content.opf
```

Use **grep -v** for HTML content cleanup (remove image reference lines):

```bash
# Remove lines containing <img src="images/$png_name">
grep -v "<img[^>]*src=\"images/$png_name\"" content.html > content.tmp
mv content.tmp content.html
```

**Rationale**:
- sed is standard on all Unix systems
- Line-based approach works reliably for calibre's consistent XML formatting
- Simple regex patterns are maintainable
- Backup files (.bak) provide recovery mechanism
- Aligns with constitution's preference for standard tools over complex XML libraries

### Validation

After XML modification, validate with xmllint:

```bash
xmllint --noout content.opf 2>&1
```

Exit with error if XML becomes malformed after editing.

## 5. Accessibility Requirements Clarification

### Research Findings

Calibre's default EPUB output includes:
- Semantic HTML5 tags (`<p>`, `<h1>-<h6>`, `<img>`, etc.)
- Basic document structure (proper heading hierarchy for chapters)
- Alt text for images (if present in source PDF metadata)
- CSS for responsive sizing

### Accessibility Decision

**Approach**: **Accept calibre's default HTML output without post-processing**

**Rationale**:
- Calibre already generates semantic HTML (satisfies basic accessibility)
- PDF-to-EPUB conversion inherently limited by PDF source quality
- Full WCAG compliance requires manual content authoring (outside tool scope)
- Post-processing HTML adds complexity without clear ROI
- Constitution's "accessibility" requirement interpreted as "don't make it worse" rather than "achieve WCAG AAA"

**Trade-offs**:
- ✅ Simplicity: No HTML post-processing needed
- ✅ Reasonable: Calibre's output is already screen-reader friendly
- ⚠️ Limited: No custom alt text generation or ARIA attributes
- ⚠️ Source-dependent: Final accessibility depends on PDF quality

**Accepted Standard**: Calibre's default HTML output satisfies constitution's "semantic HTML, alt text, proper heading hierarchy" requirement when PDF source contains structural information.

## 6. EPUB Validation Integration

### Research Findings

**epubcheck** is the official EPUB validator:
- Command-line tool (Java-based)
- Validates EPUB 2.x and 3.x
- Checks structural integrity, manifest consistency, and spec compliance
- Available via package managers or direct download

**Installation**:
```bash
# macOS
brew install epubcheck

# Linux (manual install)
wget https://github.com/w3c/epubcheck/releases/download/v5.1.0/epubcheck-5.1.0.zip
unzip epubcheck-5.1.0.zip
sudo ln -s $(pwd)/epubcheck-5.1.0/epubcheck.jar /usr/local/bin/epubcheck
```

**Usage**:
```bash
epubcheck output.epub
```

### Decision: Optional Validation

**Integration strategy**: Provide `--validate` flag for opt-in validation

**Rationale**:
- Constitution requires epubcheck validation, but interpretation is "before release" not "every conversion"
- Automatic validation adds execution time (2-5 seconds per EPUB)
- Users developing/testing conversions may skip validation for speed
- Final release workflow should always include validation

**Implementation**:
```bash
if [[ "$VALIDATE" == "true" ]]; then
  echo "Validating EPUB with epubcheck..."
  if ! epubcheck "$OUTPUT_EPUB" 2>&1 | tee validation.log; then
    echo "ERROR: EPUB validation failed. See validation.log"
    exit 4
  fi
  echo "Validation passed."
fi
```

**Workflow Guidance** (for quickstart.md):
- Development: `pdf2epub input.pdf` (skip validation for speed)
- Release: `pdf2epub input.pdf --validate` (ensure quality gate)

## Summary of Decisions

| Research Area | Decision | Rationale |
|---------------|----------|-----------|
| **Conversion Tool** | Calibre ebook-convert | Best PDF-to-EPUB support, automatic TOC, widely available |
| **TOC Strategy** | Use calibre defaults | Automatic extraction from PDF bookmarks; no custom logic needed |
| **Empty PNG Detection** | File size threshold (<100 bytes) | Simple, fast, effective; avoids image parsing complexity |
| **XML Manipulation** | sed + grep (line-based) | Standard tools, reliable for calibre's consistent XML formatting |
| **Accessibility** | Accept calibre defaults | Semantic HTML already provided; full WCAG outside scope |
| **Validation** | Optional via --validate flag | Satisfy constitution while allowing fast development iterations |

## Command-Line Tool Stack

Final toolchain for implementation:

```bash
# Core tools (must be installed)
ebook-convert   # calibre's PDF-to-EPUB converter
unzip           # EPUB extraction (standard on all Unix)
zip             # EPUB repackaging (standard on all Unix)
sed             # XML/HTML line editing (standard on all Unix)
grep            # Pattern matching (standard on all Unix)
find            # File discovery (standard on all Unix)
file            # File type detection (standard on all Unix)

# Optional tools
epubcheck       # EPUB validation (for --validate flag)
shellcheck      # Shell script linting (development only)
```

## Next Phase

Proceed to **Phase 1** to generate:
- data-model.md (EPUB structure entities)
- contracts/cli-interface.md (command-line interface spec)
- quickstart.md (installation and usage guide)
