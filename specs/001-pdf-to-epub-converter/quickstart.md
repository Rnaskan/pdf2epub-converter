# Quick Start Guide: PDF-to-EPUB Converter

**Tool**: pdf2epub
**Version**: 1.0.0
**Last Updated**: 2025-11-03

## Installation

### Prerequisites

This tool requires several command-line utilities. Most are standard on Unix systems; calibre and epubcheck need installation.

#### macOS Installation

```bash
# Install Homebrew if not already installed
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install required tools
brew install calibre

# Optional: Install epubcheck for validation
brew install epubcheck
```

#### Linux (Ubuntu/Debian) Installation

```bash
# Install calibre
sudo apt-get update
sudo apt-get install -y calibre

# Standard tools (usually pre-installed)
sudo apt-get install -y unzip zip xmllint

# Optional: Install epubcheck
sudo apt-get install -y epubcheck
```

#### Linux (RHEL/CentOS/Fedora) Installation

```bash
# Install calibre
sudo yum install -y calibre

# Standard tools (usually pre-installed)
sudo yum install -y unzip zip libxml2

# Optional: Install epubcheck (manual install)
wget https://github.com/w3c/epubcheck/releases/download/v5.1.0/epubcheck-5.1.0.zip
unzip epubcheck-5.1.0.zip
sudo ln -s $(pwd)/epubcheck-5.1.0/epubcheck.jar /usr/local/bin/epubcheck
```

### Verify Installation

```bash
# Check calibre
ebook-convert --version

# Check standard tools
unzip -v && zip -v && sed --version && grep --version

# Check optional tools
epubcheck --version  # Only if installed
```

## Basic Usage

### Convert a Single PDF

```bash
./pdf2epub mybook.pdf
```

**What happens**:
1. PDF converted to EPUB format
2. Empty PNG images detected and removed
3. Manifest and HTML files cleaned
4. Final EPUB saved to `./epub/mybook.epub`

**Expected output**:
```
Converting PDF to EPUB...
Conversion complete: /tmp/intermediate.epub

Analyzing EPUB structure...
Found 12 PNG files in EPUB package

Detecting empty images (threshold: 100 bytes)...
Found empty PNG: image003.png (0 bytes)
Found empty PNG: image008.png (87 bytes)

Removing empty PNG files...
Deleted 2 files

Updating content.opf manifest...
Removed 2 manifest entries

Cleaning HTML content files...
Cleaned text/chapter001.html
Cleaned text/chapter004.html
Modified 2 HTML files

Repackaging EPUB...
Validating EPUB structure...
✓ EPUB structure valid

Cleanup complete:
  - Deleted 2 empty PNG files
  - Removed 2 manifest entries
  - Cleaned 2 HTML files
  - Original size: 8.2 MB
  - Final size: 7.9 MB
  - Saved: 312 KB (3.8%)

Output: ./epub/mybook.epub
```

### Specify Custom Output Directory

```bash
./pdf2epub mybook.pdf -o ~/Documents/ebooks
```

Creates `~/Documents/ebooks/mybook.epub`.

### Handle PDFs with Spaces in Filename

```bash
./pdf2epub "My Book Title.pdf"
```

Always quote filenames with spaces.

## Manual Verification

### Test in E-Reader Applications

After conversion, manually verify EPUB quality:

**macOS (Apple Books)**:
```bash
open ./epub/mybook.epub
```

Check:
- ✅ Book opens without errors
- ✅ Table of contents navigates correctly
- ✅ All text readable and formatted
- ✅ No broken image placeholders
- ✅ Page transitions smooth

**Linux (Calibre E-book Viewer)**:
```bash
ebook-viewer ./epub/mybook.epub
```

**Cross-Platform (Adobe Digital Editions)**:
- Download ADE from adobe.com
- Open EPUB and verify rendering

### Inspect EPUB Structure (Debugging)

```bash
# Keep temporary files for inspection
./pdf2epub mybook.pdf --keep-temp

# Output shows temp directory:
# Temporary files kept at: /tmp/pdf2epub.Xt7K2A

# Unzip and inspect
cd /tmp/pdf2epub.Xt7K2A
ls -la
cat OEBPS/content.opf  # Check manifest
```

## Advanced Options

### Adjust Empty Image Threshold

**Default: 100 bytes** - Conservative; catches obviously empty files

```bash
# More aggressive (flag images < 500 bytes)
./pdf2epub mybook.pdf --threshold 500

# Very conservative (only 0-byte files)
./pdf2epub mybook.pdf --threshold 0
```

**When to adjust**:
- PDF has many small icons/logos → Lower threshold (50-100)
- PDF has placeholder graphics → Higher threshold (200-500)
- Unsure → Start with default, inspect results

### Validate EPUB Compliance

```bash
./pdf2epub mybook.pdf --validate
```

Runs epubcheck to verify EPUB 3.x specification compliance. Use for production releases.

**If validation fails**:
```
ERROR: EPUB validation failed. See validation.log

# Check errors
cat validation.log
```

Common validation errors:
- Missing mimetype file (tool bug - report issue)
- Broken internal links (source PDF issue)
- Invalid HTML tags (calibre conversion quirk)

### Batch Convert Multiple PDFs

```bash
# Simple loop
for pdf in *.pdf; do
  ./pdf2epub "$pdf"
done

# With error handling
for pdf in *.pdf; do
  echo "Converting $pdf..."
  if ./pdf2epub "$pdf"; then
    echo "✓ Success: $pdf"
  else
    echo "✗ Failed: $pdf"
  fi
done
```

## Troubleshooting

### Error: "File not found"

```
ERROR: File not found: mybook.pdf
```

**Solution**: Check file path and spelling
```bash
ls -la mybook.pdf        # Verify file exists
pwd                      # Check current directory
./pdf2epub "$(pwd)/mybook.pdf"  # Use absolute path
```

### Error: "Not a valid PDF file"

```
ERROR: Not a valid PDF file: document.pdf
```

**Causes**:
- File corrupted or truncated
- File is not actually a PDF (wrong extension)
- PDF encrypted or password-protected

**Solution**:
```bash
file document.pdf        # Check actual file type
pdfinfo document.pdf     # Check PDF metadata (from poppler-utils)
qpdf --check document.pdf  # Validate PDF structure
```

### Error: "ebook-convert: command not found"

```
ERROR: ebook-convert not found. Install calibre first.
```

**Solution**: Install calibre (see Installation section above)

### Error: "Conversion failed"

```
ERROR: Conversion failed
```

**Common causes**:
- Disk full (check with `df -h`)
- Calibre crashed (large/complex PDF)
- PDF uses unsupported features

**Debug steps**:
```bash
# Try manual conversion to see calibre errors
ebook-convert mybook.pdf test.epub

# Check disk space
df -h .

# Try with simpler PDF first
./pdf2epub simple-test.pdf
```

### Warning: "No empty PNGs found"

```
Detecting empty images (threshold: 100 bytes)...
No empty PNG files found
```

**Not an error** - PDF either:
- Had no images at all
- Had only valid images (no placeholders)
- Used JPEG instead of PNG for images

Final EPUB is still valid; cleanup just had nothing to do.

### Issue: EPUB Opens But Looks Wrong

**Symptoms**:
- Missing formatting
- Strange page breaks
- Incorrect fonts

**Cause**: PDF layout doesn't convert cleanly to reflowable EPUB

**Solutions**:
1. **Accept calibre's defaults** - Most PDFs convert reasonably
2. **Adjust source PDF** - Add bookmarks for better TOC
3. **Manual post-processing** - Edit EPUB in Calibre or Sigil
4. **Consider fixed-layout EPUB** - For complex layouts (requires different tool)

### Issue: Images Deleted That Shouldn't Be

**Symptom**: Legitimate small icons/logos removed

**Solution**: Lower threshold
```bash
./pdf2epub mybook.pdf --threshold 50  # More conservative
```

Or disable image cleanup entirely (manual workaround):
```bash
# Convert without cleanup
ebook-convert mybook.pdf mybook.epub

# Manual packaging (skip cleanup scripts)
```

### Issue: EPUB Too Large

**Symptom**: EPUB bigger than expected (many empty PNGs remain)

**Solution**: Increase threshold
```bash
./pdf2epub mybook.pdf --threshold 500  # More aggressive
```

Or inspect manually:
```bash
./pdf2epub mybook.pdf --keep-temp
cd /tmp/pdf2epub.XXXXX/OEBPS/images
ls -lh *.png  # Check file sizes
```

## Performance Tips

### Large PDFs (50+ MB)

- **Expect 1-2 minutes** for conversion
- **Use SSD storage** for temp files (faster I/O)
- **Skip validation** during development (`--validate` adds time)

### Many Small PDFs (Batch Processing)

```bash
# Parallel processing (if multi-core CPU)
find . -name "*.pdf" -print0 | xargs -0 -P 4 -I {} ./pdf2epub {}

# -P 4 = run 4 conversions in parallel
```

### Network/Slow Storage

```bash
# Override temp directory to use local SSD
TMPDIR=/local/fast/disk ./pdf2epub mybook.pdf
```

## Sample PDFs for Testing

Use these test cases to verify installation:

### Test 1: Simple Text-Only PDF

```bash
# Create test PDF (requires pdflatex)
echo "\\documentclass{article}\\begin{document}Hello World\\end{document}" > test.tex
pdflatex test.tex

# Convert
./pdf2epub test.pdf
```

**Expected**: Clean conversion, no images, fast (<10 seconds)

### Test 2: PDF with Images

Use a PDF file that contains images:

```bash
./pdf2epub "pdfs/your-book-with-images.pdf"
```

**Expected**: Conversion with PNG cleanup, 1-2 minutes

### Test 3: Validation Test

```bash
./pdf2epub test.pdf --validate
```

**Expected**: epubcheck passes with 0 errors

## Getting Help

### View Built-In Help

```bash
./pdf2epub --help
```

### Check Version

```bash
./pdf2epub --version
```

### Report Issues

When reporting bugs, include:
1. Error message (full output)
2. PDF characteristics (size, pages, source)
3. Operating system and tool versions
4. Command used (with options)

## Next Steps

- **Implement the tool**: See [tasks.md](./tasks.md) for implementation breakdown
- **Read CLI contract**: See [contracts/cli-interface.md](./contracts/cli-interface.md) for complete API
- **Understand structure**: See [data-model.md](./data-model.md) for internal data flow
- **Review research**: See [research.md](./research.md) for technology decisions
