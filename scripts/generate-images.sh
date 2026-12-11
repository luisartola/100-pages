#!/bin/bash
# Image Generation and Optimization Script for Books
# Converts .drawio source files to standardized PNG images
# Supports: draw.io CLI (local) or Docker (rlespinasse/drawio-export)
#
# Standardized output (defined in STYLE-GUIDE.md):
#   - PNG at 2× scale, 20px border
#   - Minimum dimensions: 500px
#   - Both .drawio and .drawio.png kept

set -e

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Standardized export settings (from STYLE-GUIDE.md)
EXPORT_SCALE=2
EXPORT_BORDER=20
EXPORT_FORMAT="png"
MIN_DIMENSION=500

# Draw.io Docker image (fallback)
DRAWIO_DOCKER_IMAGE="rlespinasse/drawio-export:latest"

show_help() {
    cat << 'HELP'
Image Generation for Books - Draw.io to PNG

Usage: ./scripts/generate-images.sh <source-dir> [output-dir] [options]

Arguments:
  source-dir    Directory containing .drawio source files
  output-dir    Directory for PNG output (default: same as source-dir)

Options:
  --scale N     Export scale factor (default: 2)
  --border N    Border in pixels (default: 20)
  --format FMT  Output format: png, svg (default: png)
  --docker      Force Docker mode (even if local draw.io available)
  --dry-run     Show what would be done without doing it

Standardized Output (per STYLE-GUIDE.md):
  - PNG at 2× scale with 20px border
  - Naming: <name>.drawio.png (alongside <name>.drawio)
  - Minimum output dimensions: 500px

Examples:
  # Generate all PNGs from drawio files
  ./scripts/generate-images.sh books/mybook/diagrams

  # Generate into a different output dir
  ./scripts/generate-images.sh books/mybook/diagrams books/mybook/images

  # SVG output instead
  ./scripts/generate-images.sh books/mybook/diagrams --format svg

HELP
}

# Parse arguments
if [ "$1" = "-h" ] || [ "$1" = "--help" ] || [ -z "$1" ]; then
    show_help
    exit 0
fi

SOURCE_DIR="$1"
OUTPUT_DIR="${2:-$SOURCE_DIR}"
shift
[ $# -gt 0 ] && shift

FORCE_DOCKER=false
DRY_RUN=false

while [ $# -gt 0 ]; do
    case "$1" in
        --scale)   EXPORT_SCALE="$2"; shift 2 ;;
        --border)  EXPORT_BORDER="$2"; shift 2 ;;
        --format)  EXPORT_FORMAT="$2"; shift 2 ;;
        --docker)  FORCE_DOCKER=true; shift ;;
        --dry-run) DRY_RUN=true; shift ;;
        *)         echo "Unknown option: $1"; exit 1 ;;
    esac
done

# Validate source dir
if [ ! -d "$SOURCE_DIR" ]; then
    echo -e "${RED}Error:${NC} Source directory not found: $SOURCE_DIR"
    exit 1
fi

mkdir -p "$OUTPUT_DIR"

echo "════════════════════════════════════════════════════"
echo "  Draw.io Image Generation"
echo "════════════════════════════════════════════════════"
echo "Source:  $SOURCE_DIR"
echo "Output:  $OUTPUT_DIR"
echo "Format:  $EXPORT_FORMAT"
echo "Scale:   ${EXPORT_SCALE}×"
echo "Border:  ${EXPORT_BORDER}px"
echo ""

# Detect draw.io CLI
detect_drawio() {
    if [ "$FORCE_DOCKER" = "true" ]; then
        echo "docker"
        return
    fi

    # macOS app
    local mac_path="/Applications/draw.io.app/Contents/MacOS/draw.io"
    if [ -x "$mac_path" ]; then
        echo "$mac_path"
        return
    fi

    # On PATH
    local cli=$(command -v drawio 2>/dev/null || true)
    if [ -n "$cli" ]; then
        echo "$cli"
        return
    fi

    # Fallback to Docker
    if command -v docker &>/dev/null; then
        echo "docker"
        return
    fi

    echo ""
}

DRAWIO_CLI=$(detect_drawio)

if [ -z "$DRAWIO_CLI" ]; then
    echo -e "${RED}Error:${NC} No draw.io CLI or Docker found."
    echo "  Install draw.io desktop: https://www.drawio.com/"
    echo "  Or install Docker: https://docs.docker.com/get-docker/"
    exit 1
fi

if [ "$DRAWIO_CLI" = "docker" ]; then
    echo -e "${BLUE}Mode:${NC} Docker ($DRAWIO_DOCKER_IMAGE)"
else
    echo -e "${BLUE}Mode:${NC} Local CLI ($DRAWIO_CLI)"
fi
echo ""

# Export a single .drawio file
export_file() {
    local drawio_file="$1"
    local base=$(basename "$drawio_file" .drawio)
    local output_file="$OUTPUT_DIR/${base}.drawio.${EXPORT_FORMAT}"

    if [ "$DRY_RUN" = "true" ]; then
        echo -e "  ${BLUE}→${NC} [dry-run] $base.drawio → $base.drawio.${EXPORT_FORMAT}"
        return 0
    fi

    echo -e "  ${BLUE}→${NC} $base.drawio"

    if [ "$DRAWIO_CLI" = "docker" ]; then
        # Docker mode
        local abs_src=$(cd "$(dirname "$drawio_file")" && pwd)
        local abs_out=$(cd "$OUTPUT_DIR" && pwd)

        docker run --rm \
            -v "$abs_src:/data" \
            -v "$abs_out:/output" \
            $DRAWIO_DOCKER_IMAGE \
            --format "$EXPORT_FORMAT" \
            --scale "$EXPORT_SCALE" \
            --border "$EXPORT_BORDER" \
            --embed-diagram \
            --output "/output/${base}.drawio.${EXPORT_FORMAT}" \
            "/data/$(basename "$drawio_file")" 2>/dev/null

        # drawio-export may create a subdirectory; flatten it
        if [ -d "$abs_out/${base}.drawio.${EXPORT_FORMAT}" ]; then
            local found=$(find "$abs_out/${base}.drawio.${EXPORT_FORMAT}" -type f | head -1)
            if [ -n "$found" ]; then
                mv "$found" "$abs_out/${base}.drawio.${EXPORT_FORMAT}.tmp"
            fi
            rm -rf "$abs_out/${base}.drawio.${EXPORT_FORMAT}"
            [ -f "$abs_out/${base}.drawio.${EXPORT_FORMAT}.tmp" ] && \
                mv "$abs_out/${base}.drawio.${EXPORT_FORMAT}.tmp" "$abs_out/${base}.drawio.${EXPORT_FORMAT}"
        fi
    else
        # Local CLI mode
        "$DRAWIO_CLI" \
            -x \
            -f "$EXPORT_FORMAT" \
            -s "$EXPORT_SCALE" \
            -b "$EXPORT_BORDER" \
            --embed-diagram \
            -o "$output_file" \
            "$drawio_file" 2>/dev/null
    fi

    # Validate output
    if [ -f "$output_file" ]; then
        local info=$(file "$output_file")
        if echo "$info" | grep -q "PNG image data"; then
            # Check dimensions
            local dims=$(echo "$info" | grep -oE '[0-9]+ x [0-9]+' | head -1)
            local width=$(echo "$dims" | cut -d' ' -f1)
            local height=$(echo "$dims" | cut -d' ' -f3)
            local size=$(du -h "$output_file" | cut -f1)

            if [ "$width" -lt "$MIN_DIMENSION" ] 2>/dev/null || [ "$height" -lt "$MIN_DIMENSION" ] 2>/dev/null; then
                echo -e "    ${YELLOW}⚠${NC}  ${dims} — below ${MIN_DIMENSION}px minimum"
            else
                echo -e "    ${GREEN}✓${NC}  ${dims} (${size})"
            fi
        elif echo "$info" | grep -q "SVG"; then
            local size=$(du -h "$output_file" | cut -f1)
            echo -e "    ${GREEN}✓${NC}  SVG (${size})"
        else
            echo -e "    ${YELLOW}⚠${NC}  Unknown format: $info"
        fi
    else
        echo -e "    ${RED}✗${NC}  Export failed"
        return 1
    fi
}

# Process all .drawio files
count=0
errors=0

while IFS= read -r -d '' file; do
    if export_file "$file"; then
        ((count++))
    else
        ((errors++))
    fi
done < <(find "$SOURCE_DIR" -name "*.drawio" -print0 2>/dev/null | sort -z)

echo ""
echo "════════════════════════════════════════════════════"
echo -e "  ${GREEN}✓${NC} Exported: $count files"
[ "$errors" -gt 0 ] && echo -e "  ${RED}✗${NC} Errors:   $errors files"
echo "  Scale: ${EXPORT_SCALE}× | Border: ${EXPORT_BORDER}px | Format: ${EXPORT_FORMAT}"
echo "════════════════════════════════════════════════════"
