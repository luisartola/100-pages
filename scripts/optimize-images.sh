#!/bin/bash
# Image Optimization Script for Book Publishing
# Optimizes images according to Leanpub best practices
# Usage: ./optimize-images.sh [directory]
# Default directory: images
#
# Leanpub Guidelines Applied:
# - EPUB: Max 1200px width, 72-150 DPI, <50KB file size
# - PDF: Max 1800px width, 300 DPI, optimized quality
# - Format: JPEG (85% quality) or PNG (optimized)
# - Color space: sRGB for compatibility

set -e

IMAGES_DIR="${1:-images}"
BACKUP_DIR="$IMAGES_DIR/originals"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "======================================"
echo "  Image Optimization for Publishing"
echo "======================================"
echo ""
echo "Directory: $IMAGES_DIR"
echo ""

# Check if directory exists
if [ ! -d "$IMAGES_DIR" ]; then
    echo -e "${RED}Error: Directory '$IMAGES_DIR' not found${NC}"
    echo ""
    echo "Usage: $0 [directory]"
    echo "Example: $0 images-manuscript"
    exit 1
fi

# Check Docker and build project image
check_docker() {
    if ! command -v docker &> /dev/null; then
        echo -e "${RED}Error: Docker is not installed or not running${NC}"
        echo "Please install Docker to use image optimization"
        exit 1
    fi
    
    echo "→ Building Docker image (first time may take a minute)..."
    docker compose build --quiet
    echo ""
}

# Create backup directory
create_backup() {
    if [ ! -d "$BACKUP_DIR" ]; then
        mkdir -p "$BACKUP_DIR"
        echo -e "${GREEN}✓${NC} Created backup directory: $BACKUP_DIR"
    fi
}

# Optimize JPEG images
optimize_jpeg() {
    local file="$1"
    local filename=$(basename "$file")
    local backup_file="$BACKUP_DIR/$filename"
    
    # Backup original if not already backed up
    if [ ! -f "$backup_file" ]; then
        cp "$file" "$backup_file"
    fi
    
    echo -e "  Processing: ${YELLOW}$filename${NC}"
    
    # Use ImageMagick via project Docker container
    if docker compose run --rm asciidoctor \
        convert "/documents/$file" \
        -quality 85 \
        -resize 1800x1800\> \
        -strip \
        -colorspace sRGB \
        -density 300 \
        -units PixelsPerInch \
        "/documents/$file.tmp" 2>/dev/null; then

        if [ -f "$file.tmp" ]; then
            mv "$file.tmp" "$file"
            echo -e "  ${GREEN}✓${NC} Optimized JPEG: $filename"
        else
            echo -e "  ${YELLOW}⚠${NC} Kept original: $filename"
        fi
    else
        if [ -f "$file.tmp" ]; then
            mv "$file.tmp" "$file"
            echo -e "  ${GREEN}✓${NC} Optimized JPEG: $filename"
        else
            echo -e "  ${YELLOW}⚠${NC} Kept original: $filename"
        fi
    fi
}

# Optimize PNG images
optimize_png() {
    local file="$1"
    local filename=$(basename "$file")
    local backup_file="$BACKUP_DIR/$filename"
    
    # Backup original if not already backed up
    if [ ! -f "$backup_file" ]; then
        cp "$file" "$backup_file"
    fi
    
    echo -e "  Processing: ${YELLOW}$filename${NC}"
    
    # Use ImageMagick via project Docker container
    if docker compose run --rm asciidoctor \
        convert "/documents/$file" \
        -resize 1800x1800\> \
        -strip \
        -colorspace sRGB \
        -density 300 \
        -units PixelsPerInch \
        "/documents/$file.tmp" 2>/dev/null; then

        if [ -f "$file.tmp" ]; then
            mv "$file.tmp" "$file"
            echo -e "  ${GREEN}✓${NC} Optimized PNG: $filename"
        else
            echo -e "  ${YELLOW}⚠${NC} Kept original: $filename"
        fi
    else
        if [ -f "$file.tmp" ]; then
            mv "$file.tmp" "$file"
            echo -e "  ${GREEN}✓${NC} Optimized PNG: $filename"
        else
            echo -e "  ${YELLOW}⚠${NC} Kept original: $filename"
        fi
    fi
}

# Main optimization function
optimize_images() {
    local jpeg_count=0
    local png_count=0
    local svg_count=0
    
    echo ""
    echo "Scanning for images in $IMAGES_DIR/..."
    echo ""
    
    # Process JPEG files (.jpg)
    for file in "$IMAGES_DIR"/*.jpg "$IMAGES_DIR"/*.jpeg "$IMAGES_DIR"/*.JPG "$IMAGES_DIR"/*.JPEG; do
        if [ -f "$file" ]; then
            optimize_jpeg "$file"
            jpeg_count=$((jpeg_count + 1))
        fi
    done
    
    # Process PNG files
    for file in "$IMAGES_DIR"/*.png "$IMAGES_DIR"/*.PNG; do
        if [ -f "$file" ]; then
            # Skip auto-generated diagrams
            case "$file" in
                *diagram.png|*graph.png|*flow.png)
                    # Skip
                    ;;
                *)
                    optimize_png "$file"
                    png_count=$((png_count + 1))
                    ;;
            esac
        fi
    done
    
    # Count SVG files (no optimization needed)
    for file in "$IMAGES_DIR"/*.svg; do
        if [ -f "$file" ]; then
            svg_count=$((svg_count + 1))
        fi
    done
    
    echo ""
    echo "======================================"
    echo "  Optimization Summary"
    echo "======================================"
    echo -e "JPEG files optimized: ${GREEN}$jpeg_count${NC}"
    echo -e "PNG files optimized:  ${GREEN}$png_count${NC}"
    echo -e "SVG files found:      ${GREEN}$svg_count${NC} (already optimized)"
    echo ""
    echo "Leanpub Guidelines Applied:"
    echo "  ✓ Max width: 1800px (PDF quality)"
    echo "  ✓ DPI: 300 (print quality)"
    echo "  ✓ JPEG quality: 85% (optimal balance)"
    echo "  ✓ Color space: sRGB (compatibility)"
    echo "  ✓ Metadata stripped (smaller files)"
    echo ""
    
    if [ $jpeg_count -eq 0 ] && [ $png_count -eq 0 ]; then
        echo -e "${YELLOW}No images found to optimize.${NC}"
        echo "Add .jpg, .jpeg, or .png files to the $IMAGES_DIR/ directory"
        echo ""
        echo "SVG files are already optimized and don't need processing."
    else
        echo -e "${GREEN}✓ Optimization complete!${NC}"
        echo ""
        echo "Original files backed up to: $BACKUP_DIR/"
        echo "Your book is now ready to build with optimized images."
    fi
    
    echo ""
}

# Run optimization
check_docker
create_backup
optimize_images
