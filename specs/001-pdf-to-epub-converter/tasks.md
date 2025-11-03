# Tasks: PDF-to-EPUB Converter with Image Cleanup

**Input**: Design documents from `/specs/001-pdf-to-epub-converter/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/

**Note**: Per project constitution v2.0.0, tests are NOT created unless explicitly requested. This feature uses manual verification with sample PDFs.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

- **Single project**: `bin/`, `lib/`, `docs/` at repository root
- Shell scripts in bin/ (executable) and lib/ (sourced functions)

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization and basic structure

- [x] T001 Create project structure per implementation plan (bin/, lib/, test-samples/, docs/)
- [x] T002 [P] Create bin/pdf2epub skeleton script with shebang and usage function
- [x] T003 [P] Create docs/manual-test-plan.md with testing procedures for e-readers
- [x] T004 [P] Add test-samples/README.md documenting sample PDF requirements

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that MUST be complete before ANY user story can be implemented

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [x] T005 Implement argument parsing in bin/pdf2epub (getopts for -o, -t, -k, -v, -h, --help, --version)
- [x] T006 [P] Implement input validation functions in lib/input-validation.sh (file exists, readable, is PDF)
- [x] T007 [P] Implement error handling framework in bin/pdf2epub (trap cleanup on EXIT/INT/TERM, exit codes 0-4)
- [x] T008 [P] Implement logging functions in bin/pdf2epub (echo with timestamps, error/info levels)
- [x] T009 Implement help text display in bin/pdf2epub (--help option showing usage, examples)

**Checkpoint**: Foundation ready - user story implementation can now begin in parallel

---

## Phase 3: User Story 1 - Basic PDF to EPUB Conversion (Priority: P1) 🎯 MVP

**Goal**: Convert PDF files to EPUB format and save to output directory

**Independent Test**: Run `./bin/pdf2epub test-samples/simple-text.pdf` and verify EPUB created in epub/ folder; open in Apple Books/Calibre to confirm readability

### Implementation for User Story 1

- [x] T010 [P] [US1] Implement PDF input entity extraction in bin/pdf2epub (INPUT_PDF, PDF_FILENAME, PDF_BASENAME variables)
- [x] T011 [P] [US1] Implement output directory management in bin/pdf2epub (mkdir -p for OUTPUT_DIR, overwrite confirmation)
- [x] T012 [US1] Integrate calibre ebook-convert in bin/pdf2epub (call ebook-convert with PDF input, create intermediate EPUB)
- [x] T013 [US1] Implement temporary file management in bin/pdf2epub (mktemp for INTERMEDIATE_EPUB, cleanup trap)
- [x] T014 [US1] Implement EPUB move to output directory in bin/pdf2epub (copy intermediate to OUTPUT_DIR with original basename)
- [x] T015 [US1] Add success reporting in bin/pdf2epub (print output path, file size)

**Checkpoint**: At this point, User Story 1 should be fully functional and testable independently

**Manual Verification**:
1. Convert test-samples/simple-text.pdf
2. Verify epub/simple-text.epub created
3. Open in Apple Books - check text readable
4. Open in Calibre - check text readable
5. Verify file size reasonable (< PDF size typically)

---

## Phase 4: User Story 2 - Automatic Empty Image Removal (Priority: P2)

**Goal**: Detect and remove empty PNG files from EPUB package, clean all references

**Independent Test**: Convert a PDF that generates empty PNGs (test-samples/with-images.pdf); unzip resulting EPUB and verify no empty PNG files exist, content.opf has no broken references, HTML files have no <img> tags for deleted files

### Implementation for User Story 2

- [x] T016 [P] [US2] Implement EPUB unpacking in bin/pdf2epub (unzip EPUB to WORK_DIR, find content.opf path)
- [x] T017 [P] [US2] Implement empty PNG detection in bin/pdf2epub (find PNG files below threshold, verify with file command)
- [x] T018 [US2] Implement PNG file deletion in bin/pdf2epub (rm empty PNGs, track deleted filenames array)
- [x] T019 [US2] Implement content.opf manifest update in bin/pdf2epub (sed to remove manifest <item> entries for deleted PNGs)
- [x] T020 [US2] Implement manifest XML validation in bin/pdf2epub (xmllint --noout to verify valid XML after sed)
- [x] T021 [US2] Implement HTML content cleanup in bin/pdf2epub (grep -v to remove <img> lines referencing deleted PNGs)
- [x] T022 [US2] Implement EPUB repackaging in bin/pdf2epub (zip -r with mimetype first uncompressed, then rest)
- [x] T023 [US2] Integrate cleanup pipeline in bin/pdf2epub (call unpack → detect → delete → update manifest → clean HTML → repack)
- [x] T024 [US2] Add cleanup reporting in bin/pdf2epub (print deleted PNG count, manifest entries removed, HTML files modified, size reduction)

**Checkpoint**: At this point, User Stories 1 AND 2 should both work independently

**Manual Verification**:
1. Convert test-samples/with-images.pdf
2. Unzip epub/with-images.epub to temp folder
3. Check no empty PNGs in images/ folder: `find . -name "*.png" -size -100c`
4. Check content.opf has no references to deleted images
5. Check HTML files have no <img> tags with src pointing to deleted files
6. Open EPUB in e-reader - verify no broken image placeholders

---

## Phase 5: User Story 3 - Organized Output Management (Priority: P3)

**Goal**: Provide flexible output directory options and handle existing file conflicts

**Independent Test**: Run multiple conversions with different -o options; verify files created in correct locations; test overwrite confirmation when file exists

### Implementation for User Story 3

- [x] T025 [P] [US3] Implement output directory creation in bin/pdf2epub (mkdir -p with error handling for permissions)
- [x] T026 [US3] Implement existing file detection in bin/pdf2epub (test -f for OUTPUT_EPUB, prompt user for overwrite)
- [x] T027 [US3] Add output path reporting in bin/pdf2epub (echo final EPUB location with full path)

**Checkpoint**: All user stories should now be independently functional

**Manual Verification**:
1. Run `./bin/pdf2epub test.pdf` - verify epub/ created if doesn't exist
2. Run `./bin/pdf2epub test.pdf -o ~/ebooks` - verify ~/ebooks/ used
3. Run same command twice - verify overwrite prompt appears
4. Answer 'n' to prompt - verify script exits without overwriting
5. Answer 'y' to prompt - verify file overwritten

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Improvements that affect multiple user stories

- [ ] T028 [P] Add shellcheck validation to all scripts (run shellcheck bin/pdf2epub lib/*.sh, fix warnings)
- [ ] T029 [P] Implement optional epubcheck validation in lib/epub-repack.sh (if --validate flag, run epubcheck after packaging)
- [ ] T030 [P] Add threshold configuration in bin/pdf2epub (support -t/--threshold option, default 100 bytes)
- [ ] T031 [P] Add keep-temp debugging support in bin/pdf2epub (support -k/--keep-temp option, skip cleanup, print temp dir)
- [ ] T032 [P] Add version display in bin/pdf2epub (--version option showing tool and dependency versions)
- [ ] T033 [P] Implement environment variable support in bin/pdf2epub (PDF2EPUB_OUTPUT_DIR, PDF2EPUB_THRESHOLD)
- [ ] T034 [P] Add detailed error messages for missing dependencies in bin/pdf2epub (check for ebook-convert, unzip, zip, xmllint)
- [ ] T035 [P] Add progress indicators in bin/pdf2epub (echo status before each major step)
- [ ] T036 [P] Create test-samples/simple-text.pdf sample file for testing (small PDF with text only)
- [ ] T037 [P] Create test-samples/with-images.pdf sample file for testing (PDF that generates empty PNGs)
- [ ] T038 [P] Document manual test procedures in docs/manual-test-plan.md (detailed steps for each user story)
- [ ] T039 Make bin/pdf2epub executable (chmod +x bin/pdf2epub)
- [ ] T040 Run quickstart.md validation (follow all examples in quickstart.md, verify they work)

---

## Phase 7: Post-MVP Enhancements (Implemented)

**Purpose**: Features added after initial MVP completion to improve functionality

### User Story 4 - Smart Cover Page Setup

- [x] T041 [P] [US4] Locate index-1_1.jpg in converted EPUB content
- [x] T042 [P] [US4] Find or create cover_image.jpg in EPUB structure
- [x] T043 [US4] Replace cover_image.jpg content with index-1_1.jpg content (cp command)
- [x] T044 [US4] Find cover item ID in content.opf manifest
- [x] T045 [US4] Update/add cover metadata in content.opf (meta name="cover")
- [x] T046 [US4] Validate XML structure after cover metadata changes
- [x] T047 [US4] Add cover setup logging and error handling
- [x] T048 [US4] Test cover page with sample PDFs (verify cover_image.jpg matches index-1_1.jpg)

**Checkpoint**: Cover page feature functional - e-readers display first page as cover

### User Story 5 - Batch File Conversion

- [x] T049 [P] [US5] Change INPUT_PDF variable to INPUT_PDFS array in argument parsing
- [x] T050 [P] [US5] Update parse_arguments to collect multiple PDF paths
- [x] T051 [US5] Refactor main workflow into convert_single_pdf function
- [x] T052 [US5] Change all exit statements to return statements in convert_single_pdf
- [x] T053 [US5] Implement main loop to process INPUT_PDFS array
- [x] T054 [US5] Add progress indicators (Processing file X of Y)
- [x] T055 [US5] Track success/failure counts during batch processing
- [x] T056 [US5] Display conversion summary for multiple files
- [x] T057 [US5] List failed files in summary output
- [x] T058 [US5] Update usage/help text with multiple file examples
- [x] T059 [US5] Update README.md with batch conversion examples
- [x] T060 [US5] Test with wildcard patterns (*.pdf)
- [x] T061 [US5] Test with multiple explicit file paths
- [x] T062 [US5] Fix arithmetic expansion bug (((count++)) to count=$((count+1)))

**Checkpoint**: Batch conversion functional - can process multiple PDFs with summary

**Manual Verification**:
1. Convert 3 PDFs with wildcard: `./bin/pdf2epub pdfs/*.pdf`
2. Verify all 3 EPUBs created in epub/ folder
3. Check summary shows Total: 3, Successful: 3, Failed: 0
4. Verify each EPUB has cover_image.jpg matching index-1_1.jpg
5. Open EPUBs in e-reader - verify covers display correctly

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3-5)**: All depend on Foundational phase completion
  - User stories can then proceed in parallel (if staffed)
  - Or sequentially in priority order (P1 → P2 → P3)
- **Polish (Phase 6)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 2 (P2)**: Can start after Foundational (Phase 2) - Builds on US1 but can be tested independently
- **User Story 3 (P3)**: Can start after Foundational (Phase 2) - Enhances US1 but independently testable

### Within Each User Story

- Core implementation before integration
- Story complete before moving to next priority
- Per constitution: Manual verification replaces automated tests

### Parallel Opportunities

- All Setup tasks marked [P] can run in parallel
- All Foundational tasks marked [P] can run in parallel (within Phase 2)
- Once Foundational phase completes, all user stories can start in parallel (if team capacity allows)
- All Polish tasks marked [P] can run in parallel

---

## Parallel Example: User Story 2

```bash
# Launch all library functions for User Story 2 together:
Task: "Implement EPUB unpacking in lib/epub-unpack.sh"
Task: "Implement empty PNG detection in lib/image-cleanup.sh"
# (These can be written in parallel as they're separate files)

# Then sequential integration tasks:
Task: "Integrate cleanup pipeline in bin/pdf2epub"
# (Depends on library functions being complete)
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (CRITICAL - blocks all stories)
3. Complete Phase 3: User Story 1
4. **STOP and VALIDATE**: Test User Story 1 independently with manual verification
5. If working, this is a usable MVP (basic PDF-to-EPUB conversion)

### Incremental Delivery

1. Complete Setup + Foundational → Foundation ready
2. Add User Story 1 → Manual test → **MVP Released** (basic converter)
3. Add User Story 2 → Manual test → **v1.1** (with image cleanup)
4. Add User Story 3 → Manual test → **v1.2** (with output management)
5. Add Polish tasks → **v2.0** (production-ready with validation, debugging)

### Parallel Team Strategy

With multiple developers:

1. Team completes Setup + Foundational together
2. Once Foundational is done:
   - Developer A: User Story 1 (T010-T015)
   - Developer B: User Story 2 library functions (T016-T017, T018-T022 in parallel)
   - Developer C: User Story 3 (T025-T027) + Polish tasks
3. Stories complete and integrate independently

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story should be independently completable and testable
- Per constitution v2.0.0: Manual verification replaces automated tests
- shellcheck validation ensures code quality (constitution requirement)
- Commit after each task or logical group
- Stop at any checkpoint to validate story independently
- Avoid: vague tasks, same file conflicts, cross-story dependencies that break independence

---

## Constitution Compliance Tracking

### Quality-First Conversion (Principle I)

- ✅ T006: Input validation ensures file integrity
- ✅ T012: calibre ebook-convert preserves PDF content
- ✅ T038: Manual test plan documents verification procedures

### Format Fidelity (Principle II)

- ✅ T020: xmllint validation ensures content.opf stays valid
- ✅ T022: Proper EPUB repackaging maintains structure
- ✅ T029: Optional epubcheck validation for production releases

### User-Centric Output (Principle III)

- ✅ T012: calibre handles TOC extraction from PDF bookmarks
- ✅ T021: Clean image references preserve reading context
- ✅ T011: Organized output folder improves usability

### Development Workflow

- ✅ All tasks use shell scripts (bash) only
- ✅ Standard Unix utilities (sed, grep, find, xmllint, zip/unzip)
- ✅ T028: shellcheck validation required
- ✅ T007: Error handling with proper exit codes
- ✅ T009: Usage documentation (help text)
