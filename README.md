# PDF-to-EPUB Converter

A command-line tool that converts PDF files to EPUB format with automatic empty PNG image cleanup. Built with shell scripts for simplicity and portability.

## Features

### Core Conversion
- ✅ **PDF to EPUB Conversion**: Uses calibre's ebook-convert for high-quality conversion
- ✅ **Automatic Image Cleanup**: Detects and removes empty PNG placeholder images
- ✅ **Manifest Cleaning**: Updates content.opf to remove deleted image references
- ✅ **Content Cleaning**: Removes broken image references from HTML files
- ✅ **Organized Output**: Saves converted files to epub/ folder with original filenames

### Enhanced Features
- ✅ **Smart Cover Page**: Automatically replaces cover_image.jpg with first page content (index-1_1.jpg)
- ✅ **Batch Conversion**: Process multiple PDFs in a single command with wildcards
- ✅ **Conversion Summary**: Shows success/failure statistics for batch operations
- ✅ **Progress Indicators**: Displays "Processing file X of Y" for multiple files

### Configuration & Debugging
- ✅ **Configurable Threshold**: Adjust empty image detection sensitivity
- ✅ **Optional Validation**: Run epubcheck to verify EPUB compliance
- ✅ **Debug Mode**: Keep temporary files for troubleshooting
- ✅ **Environment Variables**: Set defaults via PDF2EPUB_OUTPUT_DIR and PDF2EPUB_THRESHOLD

## Installation

### Prerequisites

**macOS**:
```bash
brew install calibre
```

**Linux (Ubuntu/Debian)**:
```bash
sudo apt-get update
sudo apt-get install -y calibre libxml2-utils
```

**Optional**: Install epubcheck for validation
```bash
brew install epubcheck  # macOS
# OR
sudo apt-get install epubcheck  # Linux
```

### Setup

```bash
# Clone or download this repository
cd /path/to/ebook

# Make the script executable (if not already)
chmod +x bin/pdf2epub

# Test installation
./bin/pdf2epub --version
```

## Usage

### Basic Conversion

```bash
# Convert single file
./bin/pdf2epub mybook.pdf
```

This converts `mybook.pdf` to `epub/mybook.epub` with default settings.

### Multiple File Conversion

Convert multiple PDFs in a single command:

```bash
# Convert specific files
./bin/pdf2epub book1.pdf book2.pdf book3.pdf

# Convert all PDFs in a directory
./bin/pdf2epub pdfs/*.pdf

# Convert all PDFs with custom output
./bin/pdf2epub *.pdf -o ~/ebooks
```

The tool will process each file sequentially and display a summary at the end.

### With Options

```bash
# Custom output directory
./bin/pdf2epub mybook.pdf -o ~/ebooks

# Adjust empty image threshold (more aggressive cleanup)
./bin/pdf2epub mybook.pdf --threshold 500

# Enable EPUB validation
./bin/pdf2epub mybook.pdf --validate

# Debug mode (keep temporary files)
./bin/pdf2epub mybook.pdf --keep-temp

# Combined options
./bin/pdf2epub "Piano Course.pdf" -o ~/ebooks -t 200 -v
```

### Using PDFs in a Folder

If you have PDFs in a folder (e.g., `pdfs/`):

```bash
# Convert single file
./bin/pdf2epub "pdfs/your-book.pdf"

# Convert all PDFs in the folder
./bin/pdf2epub pdfs/*.pdf
```

Converted EPUBs will be in the `epub/` folder.

## Command-Line Options

| Option | Description | Default |
|--------|-------------|---------|
| `-o, --output DIR` | Output directory | `./epub` |
| `-t, --threshold N` | Empty image threshold (bytes) | `100` |
| `-k, --keep-temp` | Keep temporary files | `false` |
| `-v, --validate` | Run epubcheck validation | `false` |
| `-h, --help` | Show help message | - |
| `--version` | Show version info | - |

## Environment Variables

- `PDF2EPUB_OUTPUT_DIR`: Default output directory
- `PDF2EPUB_THRESHOLD`: Default empty image threshold

```bash
export PDF2EPUB_OUTPUT_DIR=~/ebooks
export PDF2EPUB_THRESHOLD=200
./bin/pdf2epub mybook.pdf
```

## Exit Codes

| Code | Meaning |
|------|---------|
| 0 | Success |
| 1 | Input error (file not found, not readable, or invalid PDF) |
| 2 | Conversion failed (calibre error or not installed) |
| 3 | Cleanup failed (XML malformed, zip error, or permissions) |
| 4 | Validation failed (epubcheck detected errors, only with `-v`) |

## How It Works

1. **Validation**: Checks input PDF exists and is readable
2. **Conversion**: Converts PDF to EPUB using calibre's ebook-convert
3. **Unpacking**: Extracts EPUB contents for inspection
4. **Detection**: Finds PNG files below size threshold (default 100 bytes)
5. **Deletion**: Removes empty PNG files
6. **Manifest Update**: Cleans content.opf (EPUB manifest)
7. **Content Cleanup**: Removes broken image references from HTML
8. **Cover Setup**: Sets index-1_1.jpg as the EPUB cover image
9. **Repackaging**: Creates final EPUB with proper structure
10. **Validation**: Runs epubcheck if requested
11. **Output**: Saves to epub/ folder with original filename

## Testing

### Manual Testing

See [docs/manual-test-plan.md](docs/manual-test-plan.md) for comprehensive testing procedures.

### Quick Test

```bash
# Test with a PDF file
./bin/pdf2epub "pdfs/your-book.pdf"

# Check output
ls -lh epub/

# Open in e-reader
open epub/*.epub  # macOS
```

### Sample PDFs

See [test-samples/README.md](test-samples/README.md) for information about creating test PDF files.

## Project Structure

```
.
├── bin/
│   └── pdf2epub              # Main executable script
├── lib/
│   └── input-validation.sh   # Input validation functions
├── docs/
│   └── manual-test-plan.md   # Testing procedures
├── test-samples/
│   └── README.md             # Test PDF requirements
├── pdfs/                     # Sample PDFs (existing)
├── epub/                     # Output directory (created)
└── specs/                    # Design documents
    └── 001-pdf-to-epub-converter/
        ├── spec.md           # Feature specification
        ├── plan.md           # Implementation plan
        ├── tasks.md          # Task breakdown
        ├── research.md       # Technical decisions
        ├── data-model.md     # Data structures
        ├── quickstart.md     # Usage guide
        └── contracts/        # CLI interface contract
```

## Constitution Compliance

This project adheres to the [PDF-to-EPUB Conversion Tool Constitution](. specify/memory/constitution.md) v2.0.0:

- ✅ **Quality-First Conversion**: Content integrity preserved, manual verification supported
- ✅ **Format Fidelity**: EPUB 3.x compliance, epubcheck validation available
- ✅ **User-Centric Output**: TOC extracted from PDFs, accessibility via calibre defaults
- ✅ **Shell-Script-First**: 100% bash implementation, no Python/Node.js dependencies
- ✅ **Standard Unix Tools**: sed, awk, grep, xmllint, zip/unzip only

## Troubleshooting

### "calibre: NOT INSTALLED"

Install calibre:
```bash
brew install calibre  # macOS
sudo apt-get install calibre  # Linux
```

### "File not found" error

Check file path and use quotes for filenames with spaces:
```bash
./bin/pdf2epub "My Book.pdf"
```

### "Conversion failed"

- Verify PDF is not encrypted/password-protected
- Check PDF is valid: `file mybook.pdf`
- Try with a different PDF to isolate issue

### No empty PNGs found

This is normal if:
- PDF has no images
- PDF has only JPEG images
- All PNG images are above threshold

The tool still creates a valid EPUB.

## Documentation

- [Feature Specification](specs/001-pdf-to-epub-converter/spec.md)
- [Implementation Plan](specs/001-pdf-to-epub-converter/plan.md)
- [Manual Test Plan](docs/manual-test-plan.md)
- [Quick Start Guide](specs/001-pdf-to-epub-converter/quickstart.md)
- [CLI Contract](specs/001-pdf-to-epub-converter/contracts/cli-interface.md)

## License

MIT License - Copyright (c) 2025

## Contributing

This project follows a specification-driven development workflow:

1. Feature specifications in `specs/`
2. Implementation plans with constitution compliance
3. Manual testing with real PDF files
4. No automated unit tests (per constitution v2.0.0)

See [specs/001-pdf-to-epub-converter/](specs/001-pdf-to-epub-converter/) for the complete design documentation.

## Version

**Current Version**: 1.1.0

**Features Implemented**:
- ✅ User Story 1 (P1): Basic PDF to EPUB conversion
- ✅ User Story 2 (P2): Automatic empty image removal
- ✅ User Story 3 (P3): Organized output management
- ✅ User Story 4 (P2): Smart cover page setup
- ✅ User Story 5 (P2): Batch file conversion

**Recent Updates** (v1.1.0):
- Smart cover page: Automatically replaces cover_image.jpg with index-1_1.jpg content
- Multiple file support: Convert multiple PDFs in a single command with wildcards
- Batch conversion summary: Shows success/failure statistics for multiple files
- Enhanced progress indicators: "Processing file X of Y" for batch operations

**Status**: Production Ready - All core features implemented and tested
