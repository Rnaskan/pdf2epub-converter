# Implementation Plan: PDF-to-EPUB Converter with Image Cleanup

**Branch**: `001-pdf-to-epub-converter` | **Date**: 2025-11-03 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/001-pdf-to-epub-converter/spec.md`

## Summary

Create a command-line tool that converts PDF files to EPUB format, automatically removes empty PNG images from the resulting EPUB package, cleans all references to deleted images from metadata and content files, and saves the final EPUB to an organized epub/ output folder. The tool prioritizes simplicity through shell scripts and standard Unix utilities per project constitution.

## Technical Context

**Language/Version**: Bash shell script (bash 3.2+ for macOS compatibility, bash 4.0+ for Linux)
**Primary Dependencies**:
- calibre (ebook-convert command) for PDF-to-EPUB conversion
- unzip/zip for EPUB package manipulation
- xmllint (libxml2) for XML manipulation of content.opf
- sed/awk/grep for text processing
- find for file discovery
- file command for file type detection

**Storage**: File system only (no database); temporary working directory for EPUB unpacking
**Testing**: Manual verification with sample PDF files; shellcheck for script validation
**Target Platform**: macOS/Linux command-line environments
**Project Type**: Single command-line tool (shell script)
**Performance Goals**: Convert 10-50MB PDF files in under 2 minutes
**Constraints**: Must work with standard Unix tools; no external programming language dependencies (Python, Node.js, etc.)
**Scale/Scope**: Single-user command-line tool; processes one PDF at a time

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

### Principle I: Quality-First Conversion

- ✅ **Content Integrity**: FR-002, FR-003, FR-007 ensure PDF content is preserved through conversion, cleanup, and repackaging
- ✅ **Manual Testability**: SC-003 requires testing with 3 e-readers; SC-004 requires 95% success rate verifiable manually
- ✅ **Reading Order**: User Story 1 acceptance criteria specify text must be readable with proper formatting
- ✅ **Metadata Accuracy**: FR-005, FR-006 ensure metadata and content references stay synchronized after image removal

**Status**: PASS - All conversion requirements preserve content integrity with manual verification gates

### Principle II: Format Fidelity

- ✅ **EPUB 3.x Compliance**: FR-007 requires "valid EPUB structure"; assumptions state "Standard EPUB 3.x structure"
- ✅ **epubcheck Validation**: SC-006 explicitly requires "0 errors when validating with epubcheck"
- ✅ **Manifest Integrity**: FR-005 ensures content.opf (manifest) is updated when resources removed
- ✅ **Content Files**: FR-006 ensures HTML content files are cleaned of broken references

**Status**: PASS - Specification mandates epubcheck validation and EPUB structure compliance

### Principle III: User-Centric Output

- ⚠️ **TOC Requirement**: Constitution requires "navigable table of contents" but spec doesn't explicitly mention TOC extraction/generation
- ✅ **Chapter Breaks**: Not explicitly required for this feature (focuses on image cleanup, not content structuring)
- ✅ **Image Context**: FR-006 ensures image references are cleanly removed (preserves context by removing broken refs)
- ⚠️ **Accessibility**: Spec mentions "proper formatting" but doesn't explicitly require semantic HTML, alt text, heading hierarchy

**Status**: PARTIAL - TOC and accessibility requirements need clarification in Phase 0 research

### Development Workflow Compliance

- ✅ **Shell Script Primary Tool**: Constitution mandates shell scripts as primary; plan uses bash
- ✅ **Standard Unix Utilities**: Plan uses sed, awk, grep, xmllint, unzip/zip per constitution
- ✅ **No Python/Node.js**: No programming language dependencies; pure shell + Unix tools
- ✅ **shellcheck Validation**: Constitution requires shellcheck; specified in Technical Context
- ✅ **Error Handling**: FR-011, FR-012, FR-013 require error messages, validation, graceful exits
- ✅ **Usage Documentation**: Constitution requires help text; FR-001 implies command-line interface with help

**Status**: PASS - Technology stack fully compliant with shell-first mandate

### Overall Assessment

**Constitution Compliance**: ✅ PASS (with Phase 0 clarifications)

**Required Clarifications for Phase 0**:
1. How should TOC be handled? Extract from PDF headings, use calibre's default TOC generation, or skip TOC for this feature?
2. What accessibility features are required? Basic HTML semantics only, or full WCAG compliance?

## Project Structure

### Documentation (this feature)

```text
specs/001-pdf-to-epub-converter/
├── plan.md              # This file
├── research.md          # Phase 0 output (tool selection, TOC strategy, accessibility approach)
├── data-model.md        # Phase 1 output (EPUB structure entities)
├── quickstart.md        # Phase 1 output (usage examples)
├── contracts/           # Phase 1 output (command-line interface contract)
└── checklists/
    └── requirements.md  # Existing spec quality checklist
```

### Source Code (repository root)

```text
bin/
└── pdf2epub            # Main shell script (executable)

lib/
├── epub-unpack.sh      # EPUB extraction functions
├── image-cleanup.sh    # Empty PNG detection and removal
├── manifest-update.sh  # content.opf XML manipulation
├── content-cleanup.sh  # HTML content reference cleaning
└── epub-repack.sh      # EPUB repackaging and validation

test-samples/
├── simple-text.pdf     # Test PDF with text only
├── with-images.pdf     # Test PDF generating empty PNGs
└── expected/           # Expected EPUB outputs for comparison

epub/                   # Output folder (created by script)

docs/
└── manual-test-plan.md # Manual testing procedures
```

**Structure Decision**: Single project structure (Option 1) with shell scripts in bin/ and lib/, per constitution's shell-first mandate. No separate src/ directory needed since shell scripts are self-contained. The test-samples/ folder supports manual verification per constitution (no automated unit tests).

## Complexity Tracking

**No constitution violations** - This project adheres to all constitutional principles:
- Uses shell scripts and standard Unix tools exclusively
- Manual verification strategy (no testing framework complexity)
- Single command-line tool (no multi-project complexity)
- Standard EPUB structure manipulation (no custom parser complexity)

## Phase 0: Research Plan

### Research Tasks

1. **PDF-to-EPUB Tool Selection**
   - Evaluate calibre's ebook-convert vs pandoc vs other command-line tools
   - Decision criteria: EPUB 3.x support, TOC generation capabilities, macOS/Linux availability
   - Document chosen tool with installation instructions

2. **Table of Contents Strategy**
   - Research how calibre handles TOC extraction from PDF headings
   - Determine if manual TOC configuration needed
   - Document default behavior and any required flags/options

3. **Empty PNG Detection Strategy**
   - Determine threshold for "empty" images (0 bytes, <1KB, specific dimensions?)
   - Research file command capabilities for image analysis
   - Document detection algorithm (file size + MIME type validation)

4. **XML Manipulation Best Practices**
   - Research xmllint capabilities for content.opf editing
   - Evaluate sed/awk vs xmllint for removing manifest entries
   - Document chosen approach with example commands

5. **Accessibility Requirements Clarification**
   - Determine minimum accessibility standards for this feature
   - Research calibre's default HTML output (semantic tags, heading hierarchy)
   - Document accepted trade-offs (use calibre defaults vs custom post-processing)

6. **EPUB Validation Integration**
   - Research epubcheck installation and usage
   - Determine integration point (automatic validation in script vs manual verification)
   - Document validation workflow

### Expected Outputs

**research.md** containing:
- Tool selections with rationale
- Command-line usage patterns for each tool
- Empty PNG detection algorithm specification
- TOC handling strategy (decision documented)
- Accessibility approach (decision documented)
- epubcheck validation workflow

## Phase 1: Design Plan

### data-model.md

Document the following entities and their structure:

1. **PDF Input**
   - File path (absolute or relative)
   - Filename (base name for output)
   - File size (for progress estimation)
   - Validation status (exists, readable, valid PDF)

2. **EPUB Package (Unpacked)**
   - Working directory path (temp location)
   - META-INF/ folder (container.xml)
   - OEBPS/ or content/ folder (content.opf, HTML files, images)
   - mimetype file

3. **Content Manifest (content.opf)**
   - XML structure (package → metadata, manifest, spine)
   - manifest items (id, href, media-type attributes)
   - spine items (idref attributes)

4. **Empty PNG File**
   - File path within EPUB
   - File size (bytes)
   - Detected as empty (boolean)
   - Referenced in manifest (item id)
   - Referenced in content files (list of HTML files)

5. **Cleanup Report**
   - Images deleted (count, list of filenames)
   - Manifest entries removed (count, list of ids)
   - Content files modified (count, list of HTML filenames)
   - Final EPUB size comparison (before/after)

### contracts/

Create command-line interface specification:

**contracts/cli-interface.md**:
```
Command: pdf2epub <input-pdf> [options]

Arguments:
  input-pdf          Path to PDF file to convert (required)

Options:
  -o, --output DIR   Output directory (default: ./epub)
  -t, --threshold N  Empty image threshold in bytes (default: 100)
  -k, --keep-temp    Keep temporary working directory for debugging
  -v, --validate     Run epubcheck validation after conversion
  -h, --help         Show usage information

Exit Codes:
  0 - Success
  1 - Input file not found or invalid
  2 - Conversion failed
  3 - Cleanup failed
  4 - Validation failed (if -v specified)

Examples:
  pdf2epub mybook.pdf
  pdf2epub "Piano Course.pdf" -o ~/ebooks -v
  pdf2epub large-book.pdf --threshold 1024 --keep-temp
```

### quickstart.md

Provide usage examples and troubleshooting:

**quickstart.md**:
- Installation prerequisites (calibre, xmllint, epubcheck)
- Basic usage example with sample PDF
- Understanding output messages
- Manual verification steps (open EPUB in e-reader)
- Troubleshooting common errors (missing tools, permission issues, invalid PDFs)
- Advanced options (threshold tuning, debugging with --keep-temp)

## Next Steps

After completing Phase 0 (research.md) and Phase 1 (data-model.md, contracts/, quickstart.md), run:

```
/speckit.tasks
```

This will generate `tasks.md` with the implementation task breakdown based on this plan.
