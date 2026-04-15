#!/bin/bash

# Process PDFs with marker_single
# Usage: ./process_pdfs.sh [input_folder] [output_folder] [--html-tables]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MARKER_BIN="${SCRIPT_DIR}/.venv/bin/marker_single"

INPUT_DIR="input"
OUTPUT_DIR="output"
HTML_TABLES=false

for arg in "$@"; do
    case "$arg" in
        --html-tables) HTML_TABLES=true ;;
        *)
            if [ "$INPUT_DIR" = "input" ] && [ -d "$arg" ]; then
                INPUT_DIR="$arg"
            elif [ "$OUTPUT_DIR" = "output" ]; then
                OUTPUT_DIR="$arg"
            fi
            ;;
    esac
done

if [ ! -f "$MARKER_BIN" ]; then
    echo "Error: marker_single not found at $MARKER_BIN"
    echo "Please ensure the virtual environment is set up correctly."
    exit 1
fi

if [ ! -d "$INPUT_DIR" ]; then
    echo "Error: Input directory '$INPUT_DIR' does not exist"
    exit 1
fi

mkdir -p "$OUTPUT_DIR"

total=$(find "$INPUT_DIR" -maxdepth 1 -name "*.pdf" -type f | wc -l | tr -d ' ')

if [ "$total" -eq 0 ]; then
    echo "No PDF files found in '$INPUT_DIR'"
    exit 0
fi

echo "Found $total PDF file(s) to process"
echo "Input folder: $INPUT_DIR"
echo "Output folder: $OUTPUT_DIR"
if [ "$HTML_TABLES" = true ]; then
    echo "Table format: HTML (--html_tables_in_markdown)"
else
    echo "Table format: Markdown (default)"
fi
echo "----------------------------------------"

count=0
success=0
failed=0
batch_start=$SECONDS

for pdf in "$INPUT_DIR"/*.pdf; do
    [ -f "$pdf" ] || continue

    ((count++))
    filename=$(basename "$pdf")
    pdf_start=$SECONDS

    echo "[$count/$total] Processing: $filename"

    MARKER_ARGS=(
        "$pdf"
        --output_format markdown
        --output_dir "$OUTPUT_DIR"
        --disable_multiprocessing
        --disable_image_extraction
    )
    if [ "$HTML_TABLES" = true ]; then
        MARKER_ARGS+=(--html_tables_in_markdown)
    fi

    if "$MARKER_BIN" "${MARKER_ARGS[@]}"; then
        ((success++))
        elapsed=$(( SECONDS - pdf_start ))
        printf "✓ Success (%dm %ds)\n" $((elapsed / 60)) $((elapsed % 60))
    else
        ((failed++))
        elapsed=$(( SECONDS - pdf_start ))
        printf "✗ Failed (%dm %ds)\n" $((elapsed / 60)) $((elapsed % 60))
    fi

    echo ""
done

total_elapsed=$(( SECONDS - batch_start ))
echo "----------------------------------------"
echo "Processing complete!"
echo "Total: $total | Success: $success | Failed: $failed"
printf "Total time: %dm %ds\n" $((total_elapsed / 60)) $((total_elapsed % 60))

