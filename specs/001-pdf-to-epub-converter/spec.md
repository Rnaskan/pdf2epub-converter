# Feature Specification: PDF-to-EPUB Converter with Image Cleanup

**Feature Branch**: `001-pdf-to-epub-converter`
**Created**: 2025-11-03
**Status**: Draft
**Input**: User description: "create the shell script command do convert pdf-to-epub. It does the following:
- convert pdf file to epub (take arguments)
- In the converted epub file package, remove png entries--these are empty images.
- Modify content.opt, index.html accordingly--remove lines that contains the deleted png files.
- repackage the epub file and save it to epub/ folder."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Basic PDF to EPUB Conversion (Priority: P1)

A user has a PDF file (e.g., a piano instruction book) and wants to convert it to EPUB format so they can read it on their e-reader device. The user runs a command with the PDF file path as input and receives a clean EPUB file ready for use.

**Why this priority**: This is the core functionality that delivers immediate value. Without basic conversion, no other features matter.

**Independent Test**: Can be fully tested by providing a sample PDF file, running the conversion command, and verifying that a valid EPUB file is created in the epub/ folder that can be opened in an e-reader application.

**Acceptance Scenarios**:

1. **Given** a valid PDF file exists in the current directory, **When** user runs the converter command with the PDF filename, **Then** an EPUB file is created in the epub/ folder with the same base name
2. **Given** the PDF contains text content and images, **When** conversion completes, **Then** the EPUB file contains all text content in readable format
3. **Given** the conversion is successful, **When** user opens the EPUB in an e-reader, **Then** the content displays correctly with proper formatting

---

### User Story 2 - Automatic Empty Image Removal (Priority: P2)

During conversion, empty PNG image files are automatically detected and removed from the EPUB package, and all references to these images are cleaned from the EPUB's metadata and content files. This ensures the final EPUB file is smaller and doesn't contain unnecessary placeholders.

**Why this priority**: This prevents bloated EPUB files and eliminates confusing blank image placeholders that degrade reading experience. It's essential for quality output but depends on basic conversion working first.

**Independent Test**: Can be tested by converting a PDF that generates empty PNG files, then inspecting the resulting EPUB package to verify no empty PNG files exist and no broken image references remain in content.opf or index.html.

**Acceptance Scenarios**:

1. **Given** the initial EPUB conversion contains empty PNG files, **When** the cleanup process runs, **Then** all empty PNG files are removed from the EPUB package
2. **Given** content.opf originally referenced the deleted PNG files, **When** cleanup completes, **Then** content.opf no longer contains any references to those files
3. **Given** index.html or other content files referenced deleted images, **When** cleanup completes, **Then** those reference lines are removed from all content files

---

### User Story 3 - Organized Output Management (Priority: P3)

The converted EPUB files are automatically saved to a designated epub/ folder, keeping the workspace organized and making it easy for users to find their converted files.

**Why this priority**: Improves user experience through organization but isn't critical to core functionality. Users can still manually organize files if needed.

**Independent Test**: Can be tested by running multiple conversions and verifying that all resulting EPUB files appear in the epub/ folder with predictable naming.

**Acceptance Scenarios**:

1. **Given** the epub/ folder doesn't exist yet, **When** first conversion runs, **Then** the epub/ folder is automatically created
2. **Given** multiple PDF files are converted, **When** each conversion completes, **Then** each EPUB file is saved to the epub/ folder with its original name
3. **Given** an EPUB file with the same name already exists, **When** a new conversion with that name runs, **Then** user is notified about potential overwrite

---

### User Story 4 - Smart Cover Page Setup (Priority: P2)

The tool automatically sets the first content page (index-1_1.jpg) as the EPUB cover image. The cover_image.jpg file is replaced with the content of index-1_1.jpg, ensuring e-readers display the actual first page of the book as the cover.

**Why this priority**: Provides a professional appearance with meaningful cover images instead of generic placeholders. Essential for good user experience but depends on successful conversion.

**Independent Test**: Convert a PDF and inspect the resulting EPUB to verify that cover_image.jpg exists, contains the same content as index-1_1.jpg, and is properly referenced in the metadata.

**Acceptance Scenarios**:

1. **Given** a converted EPUB contains index-1_1.jpg, **When** cover processing runs, **Then** cover_image.jpg is created/replaced with index-1_1.jpg content
2. **Given** the EPUB manifest contains a cover item, **When** metadata is updated, **Then** the cover metadata points to cover_image.jpg with the correct ID
3. **Given** an e-reader opens the EPUB, **When** displaying the cover, **Then** the first page of the book appears as the cover image

---

### User Story 5 - Batch File Conversion (Priority: P2)

Users can convert multiple PDF files in a single command, either by specifying multiple file paths or using wildcards. The tool processes each file sequentially and displays a summary of successful and failed conversions.

**Why this priority**: Significantly improves productivity when converting multiple books or entire directories of PDFs. Essential for power users but not required for basic functionality.

**Independent Test**: Run the command with multiple PDF files and verify that each is converted to EPUB, a progress indicator shows for each file, and a summary is displayed at the end.

**Acceptance Scenarios**:

1. **Given** multiple PDF file paths are provided, **When** the conversion runs, **Then** each file is processed sequentially with clear progress indicators
2. **Given** a wildcard pattern (*.pdf) is used, **When** conversion starts, **Then** all matching PDF files are converted
3. **Given** batch conversion completes, **When** processing finishes, **Then** a summary displays total files, successful conversions, and any failures
4. **Given** one file in a batch fails, **When** conversion continues, **Then** remaining files are still processed and the failure is reported in the summary

---

### Edge Cases

- What happens when the input PDF file doesn't exist or path is invalid?
- How does the system handle PDF files with special characters or spaces in filenames?
- What if the epub/ folder already exists with read-only permissions?
- How are very large PDF files (100+ MB) handled?
- What happens if the PDF is password-protected or encrypted?
- How does the system handle PDF files with no text content (scanned images only)?
- What if the EPUB conversion produces no PNG files at all?
- How are relative vs absolute file paths handled for input PDFs?

## Requirements *(mandatory)*

### Functional Requirements

#### Core Conversion (User Stories 1-3)
- **FR-001**: System MUST accept one or more PDF file paths as command-line arguments
- **FR-002**: System MUST convert the provided PDF file(s) to EPUB format
- **FR-003**: System MUST unpackage the generated EPUB file for inspection and modification
- **FR-004**: System MUST identify and remove all empty PNG image files from the EPUB package
- **FR-005**: System MUST update content.opf to remove all references to deleted PNG files
- **FR-006**: System MUST update index.html and other content files to remove lines referencing deleted PNG files
- **FR-007**: System MUST repackage the cleaned EPUB file with valid EPUB structure
- **FR-008**: System MUST create an epub/ folder if it doesn't exist
- **FR-009**: System MUST save the final EPUB file to the epub/ folder
- **FR-010**: System MUST preserve the original filename (with .epub extension) for the output file
- **FR-011**: System MUST display clear error messages when conversion fails
- **FR-012**: System MUST validate that input file exists before attempting conversion
- **FR-013**: System MUST exit gracefully with appropriate error codes on failure

#### Cover Page Management (User Story 4)
- **FR-014**: System MUST locate index-1_1.jpg in the converted EPUB
- **FR-015**: System MUST replace cover_image.jpg content with index-1_1.jpg content
- **FR-016**: System MUST update content.opf metadata to reference cover_image.jpg as the cover
- **FR-017**: System MUST ensure cover_image.jpg and index-1_1.jpg have identical content

#### Batch Processing (User Story 5)
- **FR-018**: System MUST accept multiple PDF file paths in a single command
- **FR-019**: System MUST support wildcard patterns (*.pdf) for file selection
- **FR-020**: System MUST process multiple files sequentially
- **FR-021**: System MUST display progress indicators showing "Processing file X of Y"
- **FR-022**: System MUST continue processing remaining files if one file fails
- **FR-023**: System MUST display a summary with total/successful/failed counts for batch operations
- **FR-024**: System MUST list names of failed files in the summary

### Assumptions

- The system has access to PDF-to-EPUB conversion tools (e.g., calibre's ebook-convert, or similar utilities)
- Empty PNG files are defined as files with zero bytes or below a minimum threshold size
- The epub/ output folder will be created relative to the current working directory
- Users have sufficient disk space for temporary unpacking and repacking of EPUB files
- Standard EPUB 3.x structure is used (content.opf, index.html or similar content files)
- Users have read permissions on input PDFs and write permissions in the working directory

### Key Entities

- **PDF Source File**: The input document to be converted; has a file path, filename, and content
- **EPUB Package**: The output format containing manifest (content.opf), content files (HTML), and resources (images, fonts)
- **Empty PNG Image**: Image files within the EPUB that are zero bytes or below threshold; these are targets for removal
- **Content Manifest (content.opf)**: XML file listing all resources in the EPUB; must be updated when images are removed
- **Content Files**: HTML files (like index.html) that may reference images; must be cleaned of broken references

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Users can convert a typical PDF file (10-50 MB) to EPUB in under 2 minutes
- **SC-002**: Resulting EPUB files are 10-30% smaller after empty image removal (compared to uncleaned conversion)
- **SC-003**: Converted EPUB files open successfully in at least 3 popular e-readers (Apple Books, Calibre, Adobe Digital Editions)
- **SC-004**: 95% of conversions complete without errors for standard PDF files
- **SC-005**: All empty PNG files are successfully detected and removed in 100% of conversions
- **SC-006**: No broken image references remain in the final EPUB (0 errors when validating with epubcheck)
- **SC-007**: Users can successfully locate converted files in the epub/ folder in under 10 seconds
- **SC-008**: Command executes with a single line input (no multi-step manual process required)
