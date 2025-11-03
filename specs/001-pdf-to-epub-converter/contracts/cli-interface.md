# Command-Line Interface Contract

**Tool**: pdf2epub
**Version**: 1.0.0
**Date**: 2025-11-03

## Synopsis

```bash
pdf2epub <input-pdf> [options]
```

## Description

Converts PDF files to EPUB format with automatic empty PNG image cleanup. The tool:
1. Converts PDF to EPUB using calibre's ebook-convert
2. Unpacks the EPUB package for inspection
3. Detects and removes empty PNG image files
4. Updates content.opf (manifest) to remove deleted image references
5. Cleans HTML content files to remove broken image references
6. Repackages the EPUB with valid structure
7. Saves the cleaned EPUB to the output directory

## Arguments

### Required

**`<input-pdf>`**
- Path to PDF file to convert
- Can be absolute or relative path
- Must be readable and valid PDF format
- Spaces in filename supported (quote path)

## Options

### `-o, --output DIR`

Output directory for converted EPUB file.

- **Default**: `./epub`
- **Example**: `-o ~/Documents/ebooks`
- Creates directory if it doesn't exist
- Final EPUB filename matches input PDF basename

### `-t, --threshold N`

File size threshold (in bytes) for detecting empty PNG images.

- **Default**: `100`
- **Range**: 0-10000 (practical limit)
- **Example**: `--threshold 500` (flag PNGs < 500 bytes as empty)
- Lower values = more conservative (fewer images flagged)
- Higher values = more aggressive (more images flagged)

### `-k, --keep-temp`

Keep temporary working directory after conversion.

- **Default**: Delete temporary files on exit
- **Use case**: Debugging conversion issues, inspecting intermediate files
- Prints temporary directory path before exit
- User responsible for manual cleanup

### `-v, --validate`

Run epubcheck validation after conversion.

- **Default**: Skip validation (faster execution)
- **Requires**: epubcheck installed and in PATH
- Exits with error code 4 if validation fails
- Recommended for production/release builds

### `-h, --help`

Display usage information and exit.

- Prints synopsis, options, examples
- Exit code 0

### `--version`

Display version information and exit.

- Prints tool version and dependencies
- Exit code 0

## Exit Codes

| Code | Meaning | Typical Cause |
|------|---------|---------------|
| 0    | Success | Conversion completed without errors |
| 1    | Input error | File not found, not readable, or not a valid PDF |
| 2    | Conversion failed | ebook-convert failed, disk full, or calibre not installed |
| 3    | Cleanup failed | XML malformed after edit, unzip/zip failed, or permission error |
| 4    | Validation failed | epubcheck detected EPUB specification violations (only with -v) |

## Examples

### Basic Conversion

```bash
pdf2epub mybook.pdf
```

Converts `mybook.pdf` to `./epub/mybook.epub` with default settings.

### Specify Output Directory

```bash
pdf2epub "Piano Course Level 1.pdf" -o ~/ebooks
```

Converts PDF with spaces in filename to `~/ebooks/Piano Course Level 1.epub`.

### Adjust Empty Image Threshold

```bash
pdf2epub technical-manual.pdf --threshold 1024
```

Treats PNG files < 1KB as empty (more aggressive cleanup).

### Enable Validation

```bash
pdf2epub final-draft.pdf --validate
```

Runs epubcheck after conversion; exits with error if EPUB has specification violations.

### Debug Mode

```bash
pdf2epub problematic.pdf --keep-temp
```

Keeps temporary files for manual inspection; prints working directory path.

### Combined Options

```bash
pdf2epub "Large Book.pdf" -o ./output -t 200 -v -k
```

Custom output dir, 200-byte threshold, validation enabled, temp files kept.

## Output

### Standard Output (Success)

```
Converting PDF to EPUB...
Conversion complete: /tmp/intermediate.epub

Analyzing EPUB structure...
Found 15 PNG files in EPUB package

Detecting empty images (threshold: 100 bytes)...
Found empty PNG: image001.png (45 bytes)
Found empty PNG: image007.png (0 bytes)
Found empty PNG: image012.png (98 bytes)

Removing empty PNG files...
Deleted 3 files

Updating content.opf manifest...
Removed 3 manifest entries

Cleaning HTML content files...
Cleaned text/chapter001.html
Cleaned text/chapter003.html
Cleaned text/chapter007.html
Modified 3 HTML files

Repackaging EPUB...
Validating EPUB structure...
✓ EPUB structure valid

Cleanup complete:
  - Deleted 3 empty PNG files
  - Removed 3 manifest entries
  - Cleaned 3 HTML files
  - Original size: 12.5 MB
  - Final size: 11.8 MB
  - Saved: 745 KB (5.8%)

Output: ./epub/mybook.epub
```

### Standard Error (Failure)

```
ERROR: File not found: missing.pdf
Use --help for usage information.
```

## Dependencies

### Required

- **calibre** (ebook-convert command)
  - Install: `brew install calibre` (macOS) or `apt-get install calibre` (Linux)
- **unzip** - Standard on all Unix systems
- **zip** - Standard on all Unix systems
- **sed** - Standard on all Unix systems
- **grep** - Standard on all Unix systems
- **find** - Standard on all Unix systems
- **file** - Standard on all Unix systems

### Optional

- **epubcheck** (for --validate flag)
  - Install: `brew install epubcheck` (macOS)
  - Or download from: https://github.com/w3c/epubcheck/releases

### Development Only

- **shellcheck** (for linting during development)
  - Install: `brew install shellcheck`

## Environment Variables

### `PDF2EPUB_OUTPUT_DIR`

Default output directory if -o not specified.

```bash
export PDF2EPUB_OUTPUT_DIR=~/Documents/ebooks
pdf2epub book.pdf  # Uses ~/Documents/ebooks
```

### `PDF2EPUB_THRESHOLD`

Default empty image threshold if -t not specified.

```bash
export PDF2EPUB_THRESHOLD=200
pdf2epub book.pdf  # Uses 200-byte threshold
```

## Configuration File

Not supported. All configuration via command-line options or environment variables.

## Security Considerations

- **Path Traversal**: Output paths are sanitized; ".." components rejected
- **Command Injection**: All user inputs quoted in shell commands
- **Temporary Files**: Created with `mktemp` in secure location
- **Cleanup**: Temporary files deleted on exit (unless --keep-temp)

## Performance

Typical conversion times (on 2020 MacBook Pro):

| PDF Size | Images | Time (no validation) | Time (with -v) |
|----------|--------|---------------------|----------------|
| 5 MB     | Few    | 15-20 seconds       | 20-25 seconds  |
| 20 MB    | Many   | 45-60 seconds       | 60-75 seconds  |
| 50 MB    | Heavy  | 90-120 seconds      | 120-150 seconds|

Bottleneck is calibre's ebook-convert; cleanup adds < 5 seconds.

## Compatibility

- **macOS**: Tested on macOS 10.15+ (bash 3.2+)
- **Linux**: Tested on Ubuntu 20.04+, CentOS 8+ (bash 4.0+)
- **Windows**: Not supported (requires WSL or Cygwin)

## Error Recovery

### Interrupted Conversion

If process interrupted (Ctrl+C), temporary files cleaned automatically via trap.

### Corrupted Output

If EPUB invalid after cleanup:
1. Original intermediate EPUB preserved as `.bak` in temp dir (if --keep-temp)
2. Use `--validate` to catch errors early
3. Adjust `--threshold` if too many images deleted

### Disk Full

If disk full during conversion:
- Error code 2 returned
- Partial files in temp dir cleaned automatically
- No corrupted EPUB written to output dir

## Troubleshooting

See [quickstart.md](../quickstart.md) for detailed troubleshooting guide.
