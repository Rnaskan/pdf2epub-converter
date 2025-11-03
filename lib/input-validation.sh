#!/usr/bin/env bash
#
# input-validation.sh - Input validation functions for PDF files
#
# Functions provided:
#   validate_pdf_exists()
#   validate_pdf_readable()
#   validate_pdf_format()
#   validate_pdf_input()  # Main validation function

#######################################
# Check if PDF file exists
# Globals:
#   None
# Arguments:
#   $1 - PDF file path
# Returns:
#   0 if file exists, 1 otherwise
#######################################
validate_pdf_exists() {
  local pdf_file="$1"

  if [[ ! -f "$pdf_file" ]]; then
    return 1
  fi

  return 0
}

#######################################
# Check if PDF file is readable
# Globals:
#   None
# Arguments:
#   $1 - PDF file path
# Returns:
#   0 if file is readable, 1 otherwise
#######################################
validate_pdf_readable() {
  local pdf_file="$1"

  if [[ ! -r "$pdf_file" ]]; then
    return 1
  fi

  return 0
}

#######################################
# Check if file is a valid PDF format
# Globals:
#   None
# Arguments:
#   $1 - PDF file path
# Returns:
#   0 if file is a PDF, 1 otherwise
#######################################
validate_pdf_format() {
  local pdf_file="$1"

  # Use 'file' command to check MIME type
  if ! file "$pdf_file" | grep -q "PDF document"; then
    return 1
  fi

  return 0
}

#######################################
# Comprehensive PDF input validation
# Validates existence, readability, and format
# Globals:
#   None
# Arguments:
#   $1 - PDF file path
# Outputs:
#   Writes error messages to stderr
# Returns:
#   0 if all validations pass, 1 otherwise
#######################################
validate_pdf_input() {
  local pdf_file="$1"

  # Check if file exists
  if ! validate_pdf_exists "$pdf_file"; then
    echo "ERROR: File not found: $pdf_file" >&2
    return 1
  fi

  # Check if file is readable
  if ! validate_pdf_readable "$pdf_file"; then
    echo "ERROR: File not readable: $pdf_file" >&2
    echo "Check file permissions and try again." >&2
    return 1
  fi

  # Check if file is a valid PDF
  if ! validate_pdf_format "$pdf_file"; then
    echo "ERROR: Not a valid PDF file: $pdf_file" >&2
    echo "The file command reports: $(file "$pdf_file")" >&2
    return 1
  fi

  return 0
}
