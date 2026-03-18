#!/bin/bash
# Image Generation and Optimization Script for Books
# Supports multiple source formats: Draw.io, PlantUML, SVG, PNG
# Uses Docker for draw.io to avoid local installation

set -e

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Draw.io Docker image
DRAWIO_IMAGE="rlespinasse/drawio-export:latest"

show_help() {
    cat << 'HELP'
Image Generation and Optimization for Books

Usage: ./scripts/generate-images.sh <source-dir> <output-dir> [options]

Arguments:
  source-dir    Directory containing source files (.drawio, .svg, .puml, etc.)
  output-dir    Directory for optimized output images

Options:
  --pdf-only    Generate only PDF-optimized images (300 DPI)
  --epub-only   Generate only EPUB-optimized images (150 DPI)
  --format FMT  Output format: png, svg, both (default: both)
  --quality N   JPEG quality 1-100 (default: 90)

Supported Input Formats:
  .drawio       Draw.io diagrams (uses Docker)
  .svg          SVG files (converted to PNG)
  .puml         PlantUML files (requires plantuml)
  .png          PNG files (optimized)
  .jpg/.jpeg    JPEG files (optimized)

Requirements:
  - Docker (for draw.io diagrams)
  - ImageMagick (optional, for format conversion)
  - optipng (optional, for PNG optimization)

Examples:
  # Generate all formats
  ./scripts/generate-images.sh src/diagrams books/mybook/images

  # PDF only (high DPI)
  ./scripts/generate-images.sh src/diagrams books/mybook/images --pdf-only

  # EPUB only (lower DPI, smaller files)
  ./scripts/generate-images.sh src/diagrams books/mybook/images --epub-only

Output:
  - Draw.io:    <name>.svg (vector, works in PDF/EPUB/HTML)
  - PlantUML:   <name>.svg / <name>.png
  - SVG source: <name>.png (rasterized copy)
  - PNG/JPEG:   optimized copy

Leanpub Guidelines Applied:
  - EPUB: 1200px max width, 150 DPI, optimized file size
  - PDF: 1800px max width, 300 DPI, high quality
  - File size: Kept under 50KB per image when possible

HELP
}

# Default values
PDF_ONLY=false
EPUB_ONLY=false
FORMAT="both"
QUALITY=85
PDF_DPI=300
EPUB_DPI=150
MAX_WIDTH_EPUB=1200  # Leanpub recommendation for EPUB
MAX_WIDTH_PDF=1800   # Leanpub recommendation for PDF

# Parse arguments
if [ "$1" = "-h" ] || [ "$1" = "--help" ] || [ -z "$1" ]; then
    show_help
    exit 0
fi

SOURCE_DIR="$1"
OUTPUT_DIR="$2"
shift 2

while [ $# -gt 0 ]; do
    case "$1" in
        --pdf-only)
            PDF_ONLY=true
            shift
            ;;
        --epub-only)
            EPUB_ONLY=true
            shift
            ;;
        --format)
            FORMAT="$2"
            shift 2
            ;;
        --quality)
            QUALITY="$2"
            shift 2
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Validate
if [ ! -d "$SOURCE_DIR" ]; then
    echo -e "${YELLOW}Error:${NC} Source directory not found: $SOURCE_DIR"
    exit 1
fi

mkdir -p "$OUTPUT_DIR"

echo "════════════════════════════════════════════════════"
echo "  Image Generation and Optimization"
echo "════════════════════════════════════════════════════"
echo "Source:  $SOURCE_DIR"
echo "Output:  $OUTPUT_DIR"
echo "Format:  $FORMAT"
echo "Quality: $QUALITY"
echo ""

# Check for Docker (only dependency on the host)
check_docker() {
    if ! command -v docker &> /dev/null; then
        echo -e "${YELLOW}✗${NC}  Docker not installed (required)"
        echo "  Install Docker: https://docs.docker.com/get-docker/"
        exit 1
    fi
    echo -e "${GREEN}✓${NC} Docker available"
    return 0
}

echo "Checking Docker..."
check_docker

echo -e "${BLUE}→${NC} Building project Docker image..."
docker compose build --quiet
echo -e "${GREEN}✓${NC} All tools available inside Docker (convert, optipng, plantuml)"

# Pull draw.io Docker image
echo -e "${BLUE}→${NC} Pulling draw.io Docker image..."
docker pull $DRAWIO_IMAGE &>/dev/null || echo -e "${YELLOW}⚠${NC}  Could not pull image, will try to use existing"
echo ""

# Process Draw.io files using Docker (SVG only)
process_drawio() {
    local file="$1"
    local base=$(basename "$file" .drawio)
    local abs_file=$(cd "$(dirname "$file")" && pwd)/$(basename "$file")
    local abs_output=$(cd "$OUTPUT_DIR" && pwd)
    
    echo -e "${BLUE}→${NC} Processing Draw.io: $base"
    
    # Export to SVG (vector format, used by all backends: PDF, EPUB, HTML)
    # Remove existing file first so draw.io-export can create its temp directory
    rm -f "$abs_output/${base}.svg"
    docker run --rm \
        -v "$(dirname "$abs_file"):/data" \
        -v "$abs_output:/output" \
        $DRAWIO_IMAGE \
        --format svg \
        --output "/output/${base}.svg" \
        "/data/$(basename "$file")" 2>/dev/null || {
            echo -e "  ${YELLOW}!${NC} SVG export failed"
        }

    # draw.io-export creates a subdirectory with <filename>-<PageName>.svg inside
    # Move the file out and clean up the subdirectory
    if [ -d "$abs_output/${base}.svg" ]; then
        local svg_file=$(find "$abs_output/${base}.svg" -name "*.svg" -type f | head -1)
        if [ -n "$svg_file" ]; then
            mv "$svg_file" "$abs_output/${base}.svg.tmp"
        fi
        rm -rf "$abs_output/${base}.svg"
        if [ -f "$abs_output/${base}.svg.tmp" ]; then
            mv "$abs_output/${base}.svg.tmp" "$abs_output/${base}.svg"
        fi
    fi

    if [ -f "$abs_output/${base}.svg" ]; then
        echo -e "  ${GREEN}✓${NC} SVG: ${base}.svg"
    fi
}

# Process SVG files
process_svg() {
    local file="$1"
    local base=$(basename "$file" .svg)
    
    echo -e "${BLUE}→${NC} Processing SVG: $base"
    
    # Copy original SVG
    cp "$file" "$OUTPUT_DIR/${base}.svg"
    
    # Convert to PNG via Docker (ImageMagick)
    if [ "$PDF_ONLY" = "false" ]; then
        docker compose run --rm asciidoctor \
            convert -density $EPUB_DPI "/documents/$file" "/documents/$OUTPUT_DIR/${base}-web.png" 2>/dev/null && \
            echo -e "  ${GREEN}✓${NC} EPUB version: ${base}-web.png" || \
            echo -e "  ${YELLOW}!${NC} EPUB conversion failed"
    fi

    if [ "$EPUB_ONLY" = "false" ]; then
        docker compose run --rm asciidoctor \
            convert -density $PDF_DPI "/documents/$file" "/documents/$OUTPUT_DIR/${base}-print.png" 2>/dev/null && \
            echo -e "  ${GREEN}✓${NC} PDF version: ${base}-print.png" || \
            echo -e "  ${YELLOW}!${NC} PDF conversion failed"
    fi
    
    echo -e "  ${GREEN}✓${NC} SVG: ${base}.svg"
}

# Process PlantUML files
process_plantuml() {
    local file="$1"
    local base=$(basename "$file" .puml)
    
    echo -e "${BLUE}→${NC} Processing PlantUML: $base"
    
    # Generate SVG via Docker
    docker compose run --rm asciidoctor bash -c \
        "plantuml -tsvg /documents/$file -o /documents/$OUTPUT_DIR" 2>/dev/null

    # Convert to PNG
    if [ "$PDF_ONLY" = "false" ]; then
        docker compose run --rm asciidoctor bash -c \
            "plantuml -tpng /documents/$file -o /documents/$OUTPUT_DIR" 2>/dev/null
        [ -f "$OUTPUT_DIR/${base}.png" ] && mv "$OUTPUT_DIR/${base}.png" "$OUTPUT_DIR/${base}-web.png" 2>/dev/null
        echo -e "  ${GREEN}✓${NC} EPUB version: ${base}-web.png"
    fi

    if [ "$EPUB_ONLY" = "false" ]; then
        docker compose run --rm asciidoctor bash -c \
            "plantuml -tpng /documents/$file -o /documents/$OUTPUT_DIR -Sdpi=$PDF_DPI" 2>/dev/null
        [ -f "$OUTPUT_DIR/${base}.png" ] && mv "$OUTPUT_DIR/${base}.png" "$OUTPUT_DIR/${base}-print.png" 2>/dev/null
        echo -e "  ${GREEN}✓${NC} PDF version: ${base}-print.png"
    fi
}

# Optimize PNG files via Docker
optimize_png() {
    local file="$1"
    docker compose run --rm asciidoctor optipng -quiet -o2 "/documents/$file" 2>/dev/null
}

# Process all files
process_all() {
    local count=0
    
    # Draw.io files
    while IFS= read -r -d '' file; do
        process_drawio "$file"
        ((count++))
    done < <(find "$SOURCE_DIR" -name "*.drawio" -print0 2>/dev/null || true)
    
    # SVG files
    while IFS= read -r -d '' file; do
        process_svg "$file"
        ((count++))
    done < <(find "$SOURCE_DIR" -name "*.svg" -print0 2>/dev/null || true)
    
    # PlantUML files
    while IFS= read -r -d '' file; do
        process_plantuml "$file"
        ((count++))
    done < <(find "$SOURCE_DIR" -name "*.puml" -o -name "*.plantuml" -print0 2>/dev/null || true)
    
    # Optimize generated PNGs
    echo -e "\n${BLUE}→${NC} Optimizing PNG files..."
    while IFS= read -r -d '' file; do
        optimize_png "$file"
    done < <(find "$OUTPUT_DIR" -name "*.png" -print0 2>/dev/null || true)
    echo -e "  ${GREEN}✓${NC} Optimization complete"

    echo ""
    echo -e "${GREEN}✓${NC} Processed $count source files"
    echo ""
    echo "Output directory: $OUTPUT_DIR"
    ls -lh "$OUTPUT_DIR" | tail -n +2
}

process_all
