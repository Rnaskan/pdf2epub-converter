# Manual Test Plan: PDF-to-EPUB Converter

**Tool**: pdf2epub
**Version**: 1.0.0
**Created**: 2025-11-03

## Purpose

This document provides comprehensive manual testing procedures for the PDF-to-EPUB converter. Since the project constitution (v2.0.0) mandates manual verification over automated tests, these procedures ensure quality through systematic manual validation with e-reader applications.

## Prerequisites

### Required Software

- **Apple Books** (macOS) or **Calibre E-book Viewer** (cross-platform)
- **Adobe Digital Editions** (optional, for cross-platform validation)
- **epubcheck** (for EPUB validation)
- **unzip** (for EPUB package inspection)

### Test PDF Files

Prepare the following test PDFs in `test-samples/`:

1. **simple-text.pdf**: Small PDF with text only (< 5 MB)
2. **with-images.pdf**: PDF that generates empty PNG files during conversion
3. **special-chars.pdf**: PDF with spaces and special characters in filename
4. **large-file.pdf**: Large PDF (50-100 MB) for performance testing

## Test Suite

### TS-001: User Story 1 - Basic PDF to EPUB Conversion

**Goal**: Verify that PDF files are converted to EPUB format successfully

**Prerequisites**: Phase 1 and Phase 2 complete, User Story 1 implemented

#### TC-001.1: Basic Conversion

**Steps**:
1. Navigate to project root
2. Run: `./bin/pdf2epub test-samples/simple-text.pdf`
3. Verify output message shows success
4. Check `epub/` directory created
5. Verify `epub/simple-text.epub` exists
6. Open in Apple Books
7. Open in Calibre

**Expected Results**:
- ✅ Command executes without errors
- ✅ `epub/simple-text.epub` created
- ✅ File size reasonable (typically smaller than PDF)
- ✅ Apple Books opens EPUB without errors
- ✅ Calibre opens EPUB without errors
- ✅ All text content readable and properly formatted
- ✅ Table of contents navigable (if present in PDF)

**Pass Criteria**: All expected results met

---

#### TC-001.2: Filename with Spaces

**Steps**:
1. Create or use `"Piano Course Level 1.pdf"` in test-samples/
2. Run: `./bin/pdf2epub "test-samples/Piano Course Level 1.pdf"`
3. Verify `epub/Piano Course Level 1.epub` created
4. Open in e-reader

**Expected Results**:
- ✅ Command handles quoted filename correctly
- ✅ Output EPUB has correct name (preserves spaces)
- ✅ EPUB opens successfully

**Pass Criteria**: All expected results met

---

#### TC-001.3: Invalid Input Handling

**Steps**:
1. Run: `./bin/pdf2epub nonexistent.pdf`
2. Run: `./bin/pdf2epub /etc/passwd` (non-PDF file)
3. Run: `./bin/pdf2epub` (no arguments)

**Expected Results**:
- ✅ Error message: "File not found" (exit code 1)
- ✅ Error message: "Not a valid PDF file" (exit code 1)
- ✅ Usage message displayed (exit code 1)

**Pass Criteria**: All errors handled gracefully with appropriate messages

---

### TS-002: User Story 2 - Automatic Empty Image Removal

**Goal**: Verify empty PNG files are detected, removed, and references cleaned

**Prerequisites**: Phase 3 complete, User Story 2 implemented

#### TC-002.1: Empty PNG Detection and Removal

**Steps**:
1. Run: `./bin/pdf2epub test-samples/with-images.pdf`
2. Note output showing "Found X empty PNG files"
3. Unzip resulting EPUB: `unzip epub/with-images.epub -d /tmp/test-epub`
4. Check for empty PNGs: `find /tmp/test-epub -name "*.png" -size -100c`
5. Inspect content.opf for deleted image references
6. Inspect HTML files for <img> tags referencing deleted images
7. Open EPUB in e-reader

**Expected Results**:
- ✅ Script reports empty PNG count (e.g., "Found 3 empty PNG files")
- ✅ Script reports deletion (e.g., "Deleted 3 files")
- ✅ No empty PNG files found in unpacked EPUB
- ✅ content.opf contains no <item> entries for deleted PNGs
- ✅ HTML files contain no <img> tags with src pointing to deleted files
- ✅ EPUB opens without broken image placeholders
- ✅ File size reduced compared to uncleaned version

**Pass Criteria**: All expected results met, EPUB displays cleanly

---

#### TC-002.2: Manifest and Content Cleanup

**Steps**:
1. After TC-002.1, examine `/tmp/test-epub/OEBPS/content.opf`
2. Search for references to deleted PNG filenames
3. Examine HTML files: `grep -r "image.*\.png" /tmp/test-epub/OEBPS/`
4. Run: `xmllint --noout /tmp/test-epub/OEBPS/content.opf`

**Expected Results**:
- ✅ No manifest <item> entries for deleted PNGs
- ✅ No broken <img> references in HTML files
- ✅ xmllint reports content.opf is valid XML
- ✅ Manifest item count matches actual files in EPUB

**Pass Criteria**: All expected results met, no orphaned references

---

#### TC-002.3: Size Reduction Verification

**Steps**:
1. Convert same PDF twice: once with cleanup (default), once simulated without
2. Compare file sizes
3. Verify size reduction percentage reported

**Expected Results**:
- ✅ Cleaned EPUB is 10-30% smaller (per success criteria SC-002)
- ✅ Size reduction accurately reported in output

**Pass Criteria**: Measurable size reduction achieved

---

### TS-003: User Story 3 - Organized Output Management

**Goal**: Verify output directory management and file conflict handling

**Prerequisites**: Phase 4 complete, User Story 3 implemented

#### TC-003.1: Output Directory Creation

**Steps**:
1. Delete `epub/` directory if exists: `rm -rf epub/`
2. Run: `./bin/pdf2epub test-samples/simple-text.pdf`
3. Verify `epub/` directory created automatically

**Expected Results**:
- ✅ `epub/` directory created without errors
- ✅ EPUB file saved inside epub/

**Pass Criteria**: All expected results met

---

#### TC-003.2: Custom Output Directory

**Steps**:
1. Run: `./bin/pdf2epub test-samples/simple-text.pdf -o ~/ebooks`
2. Run: `./bin/pdf2epub test-samples/simple-text.pdf --output /tmp/test-output`
3. Verify files created in specified locations

**Expected Results**:
- ✅ `~/ebooks/simple-text.epub` created
- ✅ `/tmp/test-output/simple-text.epub` created
- ✅ Directories auto-created if they don't exist

**Pass Criteria**: All expected results met

---

#### TC-003.3: Overwrite Confirmation

**Steps**:
1. Run: `./bin/pdf2epub test-samples/simple-text.pdf`
2. Run same command again (file already exists)
3. When prompted "Overwrite? (y/n)", press 'n'
4. Run again, press 'y'

**Expected Results**:
- ✅ First run creates EPUB
- ✅ Second run prompts for confirmation
- ✅ Pressing 'n' exits without overwriting (exit code 0)
- ✅ Pressing 'y' overwrites file successfully

**Pass Criteria**: All expected results met

---

### TS-004: Polish Features

**Goal**: Verify optional features and configuration

**Prerequisites**: Phase 5 complete

#### TC-004.1: Threshold Configuration

**Steps**:
1. Run: `./bin/pdf2epub test-samples/with-images.pdf -t 50`
2. Run: `./bin/pdf2epub test-samples/with-images.pdf --threshold 500`
3. Compare empty PNG detection counts

**Expected Results**:
- ✅ Lower threshold (50) detects fewer images
- ✅ Higher threshold (500) detects more images
- ✅ Threshold value affects cleanup behavior

**Pass Criteria**: Threshold configuration works as expected

---

#### TC-004.2: Keep-Temp Debugging

**Steps**:
1. Run: `./bin/pdf2epub test-samples/simple-text.pdf -k`
2. Note temporary directory path printed
3. Inspect temporary directory contents

**Expected Results**:
- ✅ Temporary directory path displayed
- ✅ Directory contains unpacked EPUB files
- ✅ Directory not deleted after script completion

**Pass Criteria**: Debugging mode preserves temporary files

---

#### TC-004.3: EPUB Validation

**Steps**:
1. Run: `./bin/pdf2epub test-samples/simple-text.pdf --validate`
2. Review epubcheck output in console

**Expected Results**:
- ✅ epubcheck runs automatically
- ✅ No errors reported (per SC-006: 0 errors required)
- ✅ Exit code 0 if validation passes
- ✅ Exit code 4 if validation fails

**Pass Criteria**: Validation integration works correctly

---

#### TC-004.4: Help and Version

**Steps**:
1. Run: `./bin/pdf2epub --help`
2. Run: `./bin/pdf2epub --version`

**Expected Results**:
- ✅ Help displays usage, options, examples
- ✅ Version shows tool version and dependency status

**Pass Criteria**: Both commands display correct information

---

### TS-005: Edge Cases and Error Handling

**Goal**: Verify edge cases from spec.md are handled

#### TC-005.1: Permission Errors

**Steps**:
1. Create read-only parent directory
2. Try to create epub/ folder inside
3. Verify error handling

**Expected Results**:
- ✅ Clear error message about permissions
- ✅ Exit code 3 (cleanup/permission failed)

**Pass Criteria**: Permission errors handled gracefully

---

#### TC-005.2: Large Files

**Steps**:
1. Use 100+ MB PDF
2. Run conversion
3. Measure time and verify completion

**Expected Results**:
- ✅ Conversion completes (may take > 2 minutes for very large files)
- ✅ No memory errors or crashes
- ✅ EPUB created successfully

**Pass Criteria**: Large files handled without crashes

---

#### TC-005.3: No PNG Files

**Steps**:
1. Use PDF with JPEG images only (no PNGs)
2. Run conversion

**Expected Results**:
- ✅ Message: "No empty PNG files found"
- ✅ Conversion completes successfully
- ✅ EPUB created and valid

**Pass Criteria**: Absence of PNGs doesn't cause errors

---

## E-Reader Compatibility Matrix

Test each generated EPUB on multiple e-readers:

| Test Case | Apple Books | Calibre | Adobe Digital Editions | Pass? |
|-----------|-------------|---------|------------------------|-------|
| TC-001.1  | ☐ Pass ☐ Fail | ☐ Pass ☐ Fail | ☐ Pass ☐ Fail | ☐ |
| TC-002.1  | ☐ Pass ☐ Fail | ☐ Pass ☐ Fail | ☐ Pass ☐ Fail | ☐ |
| TC-003.2  | ☐ Pass ☐ Fail | ☐ Pass ☐ Fail | ☐ Pass ☐ Fail | ☐ |

**Success Criteria SC-003**: Converted EPUB files must open successfully in at least 3 popular e-readers.

---

## Performance Benchmarks

| PDF Size | Expected Time | Actual Time | Pass? |
|----------|---------------|-------------|-------|
| 5 MB     | < 20 seconds  | ______      | ☐     |
| 20 MB    | < 60 seconds  | ______      | ☐     |
| 50 MB    | < 120 seconds | ______      | ☐     |

**Success Criteria SC-001**: Users can convert a typical PDF file (10-50 MB) to EPUB in under 2 minutes.

---

## Sign-Off

**Tester Name**: ___________________
**Date**: ___________________
**Overall Result**: ☐ PASS ☐ FAIL

**Notes**:
