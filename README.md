# Marker PDF Processing Workflow

Automated PDF processing using [marker-pdf](https://github.com/VikParuchuri/marker) for converting academic papers to markdown.

## Setup

### Python Environment

- **Python Version**: 3.11.14 (pinned in `.python-version`)
- **Virtual Environment**: `.venv/` (managed by `uv`)
- **Package Manager**: [uv](https://github.com/astral-sh/uv)

### Dependencies

Core package: `marker-pdf` v1.10.2 (surya-ocr v0.17.1)

All dependencies are frozen in `requirements.txt` for reproducibility.

## Installation

1. **Install uv** (if not already installed):
   ```bash
   curl -LsSf https://astral.sh/uv/install.sh | sh
   ```

2. **Create virtual environment and install dependencies**:
   ```bash
   uv venv --python 3.11.14
   uv pip install -r requirements.txt
   ```

## Usage

### Process PDFs with the Script

```bash
./process_pdfs.sh [input_folder] [output_folder] [--html-tables]
```

**Default values:**
- Input folder: `input/`
- Output folder: `output/`
- Table format: Markdown (pure pipe syntax)

**Examples:**

```bash
# Process all PDFs in the input/ folder
./process_pdfs.sh

# Process PDFs from a custom folder
./process_pdfs.sh my_pdfs my_output

# Process with explicit paths
./process_pdfs.sh ~/Documents/papers output/processed

# Use HTML tables (better for complex multi-column tables in research papers)
./process_pdfs.sh input output --html-tables
```

### Direct marker_single Usage

```bash
.venv/bin/marker_single input.pdf \
    --output_format markdown \
    --output_dir output/ \
    --disable_multiprocessing
```

## Performance Notes

The script uses the virtual environment binary directly (`.venv/bin/marker_single`) instead of `uv run` for optimal performance:
- **No overhead** from `uv run` process spawning
- **No dependency checking** on each invocation
- **Faster execution** when processing multiple PDFs in a loop

## Updating Dependencies

To update marker-pdf to the latest version:

```bash
uv pip install --upgrade marker-pdf
uv pip freeze > requirements.txt
```

To check if marker-pdf is up to date:

```bash
uv pip list --outdated | grep marker
```

## Project Structure

```
marker_pdf/
├── .venv/                  # Virtual environment
├── .python-version         # Python version pin (3.11.14)
├── requirements.txt        # Frozen dependencies
├── process_pdfs.sh        # Batch processing script
├── input/                 # Source PDFs
└── output/               # Processed markdown files
```

## Requirements

- Python >=3.10,<4.0 (marker-pdf requirement)
- macOS, Linux, or WSL (for shell script)
- Sufficient RAM for ML models (recommend 8GB+)
- GPU recommended for faster processing (optional)

## Troubleshooting

**Issue**: `marker_single not found`
- **Solution**: Ensure `.venv/` exists and dependencies are installed: `uv pip install -r requirements.txt`

**Issue**: Out of memory errors
- **Solution**: Process PDFs one at a time or reduce batch size. The `--disable_multiprocessing` flag is already enabled.

**Issue**: Missing Python version
- **Solution**: Install Python 3.11: `uv python install 3.11`

## License

This workflow configuration is provided as-is. Please refer to [marker-pdf](https://github.com/VikParuchuri/marker) for the underlying tool's license.

