#!/bin/bash

# KDP Cover Image Validator
# Validates cover images according to Amazon KDP requirements
# Reference: https://kdp.amazon.com/en_US/help/topic/G201953020#size
#
# Runs inside Docker — all tools (identify, bc) are available in the container.

set -e

COVER_IMAGE="$1"

if [ -z "$COVER_IMAGE" ]; then
    echo "Usage: $0 <cover-image-path>"
    echo "Example: $0 books/minimal/images/cover.png"
    exit 1
fi

if [ ! -f "$COVER_IMAGE" ]; then
    echo "Error: Cover image not found: $COVER_IMAGE"
    exit 1
fi

echo "=== KDP Cover Image Validator ==="
echo "Validating: $COVER_IMAGE"
echo ""

# Get image properties using ImageMagick (always available in Docker)
WIDTH=$(identify -format "%w" "$COVER_IMAGE" 2>/dev/null || echo "0")
HEIGHT=$(identify -format "%h" "$COVER_IMAGE" 2>/dev/null || echo "0")
FORMAT=$(identify -format "%m" "$COVER_IMAGE" 2>/dev/null || echo "UNKNOWN")
COLOR_MODE=$(identify -format "%[colorspace]" "$COVER_IMAGE" 2>/dev/null || echo "UNKNOWN")

# File size (Linux stat syntax — runs inside Alpine container)
FILE_SIZE=$(stat -c%s "$COVER_IMAGE" 2>/dev/null || stat -f%z "$COVER_IMAGE" 2>/dev/null || echo "0")
FILE_SIZE_MB=$(echo "scale=2; $FILE_SIZE / 1048576" | bc)

echo "Current Specifications:"
echo "  Width: ${WIDTH}px"
echo "  Height: ${HEIGHT}px"
echo "  File Size: ${FILE_SIZE_MB}MB"
echo "  Format: $FORMAT"
echo "  Color: $COLOR_MODE"
echo ""

# Validation flags
VALID=true

# Check minimum dimensions (1000px minimum on shortest side)
echo "KDP Requirements:"
echo "  ✓ Minimum shortest side: 1000px"
if [ "$WIDTH" -lt 1000 ] || [ "$HEIGHT" -lt 1000 ]; then
    SHORTEST=$([ "$WIDTH" -lt "$HEIGHT" ] && echo "$WIDTH" || echo "$HEIGHT")
    echo "    ✗ FAIL: Current shortest side is ${SHORTEST}px"
    VALID=false
else
    SHORTEST=$([ "$WIDTH" -lt "$HEIGHT" ] && echo "$WIDTH" || echo "$HEIGHT")
    echo "    ✓ PASS: Shortest side is ${SHORTEST}px"
fi

# Check ideal dimensions (2560px minimum on longest side for best quality)
echo "  ✓ Recommended longest side: 2560px (for best quality)"
LONGEST=$([ "$WIDTH" -gt "$HEIGHT" ] && echo "$WIDTH" || echo "$HEIGHT")
if [ "$LONGEST" -lt 2560 ]; then
    echo "    ⚠ WARNING: Current longest side is ${LONGEST}px (acceptable but not ideal)"
else
    echo "    ✓ PASS: Longest side is ${LONGEST}px"
fi

# Check aspect ratio (height should be 1.6 times width for standard book covers)
echo "  ✓ Recommended aspect ratio: 1.6:1 (height 1.6x width)"
if [ "$WIDTH" -gt 0 ] && [ "$HEIGHT" -gt 0 ]; then
    RATIO=$(echo "scale=2; $HEIGHT / $WIDTH" | bc)
    RATIO_CHECK=$(echo "$RATIO >= 1.5 && $RATIO <= 1.7" | bc)
    if [ "$RATIO_CHECK" -eq 1 ]; then
        echo "    ✓ PASS: Aspect ratio is ${RATIO}:1"
    else
        echo "    ⚠ WARNING: Aspect ratio is ${RATIO}:1 (recommended 1.6:1)"
    fi
else
    echo "    ✗ FAIL: Cannot calculate aspect ratio (invalid dimensions)"
    VALID=false
fi

# Check file size (50MB maximum)
echo "  ✓ Maximum file size: 50MB"
if (( $(echo "$FILE_SIZE_MB > 50" | bc -l) )); then
    echo "    ✗ FAIL: File size ${FILE_SIZE_MB}MB exceeds 50MB limit"
    VALID=false
else
    echo "    ✓ PASS: File size is ${FILE_SIZE_MB}MB"
fi

# Check file format
echo "  ✓ Accepted formats: TIFF or JPEG"
if [ "$FORMAT" != "TIFF" ] && [ "$FORMAT" != "JPEG" ] && [ "$FORMAT" != "JPG" ]; then
    echo "    ⚠ WARNING: Current format is ${FORMAT} (KDP prefers TIFF or JPEG)"
else
    echo "    ✓ PASS: Format is $FORMAT"
fi

# Color mode check
echo "  ✓ Color mode: sRGB recommended"
if [ "$COLOR_MODE" != "sRGB" ] && [ "$COLOR_MODE" != "RGB" ]; then
    echo "    ⚠ WARNING: Current color mode is ${COLOR_MODE} (sRGB recommended)"
else
    echo "    ✓ PASS: Color mode is $COLOR_MODE"
fi

echo ""
echo "=== Common KDP Cover Dimensions ==="
echo "Paperback sizes (approximate pixel dimensions at 300 DPI):"
echo "  • 6\" x 9\": 1800 x 2700px (ratio 1.5:1)"
echo "  • 5.5\" x 8.5\": 1650 x 2550px (ratio 1.55:1)"
echo "  • 5.25\" x 8\": 1575 x 2400px (ratio 1.52:1)"
echo "  • 5\" x 8\": 1500 x 2400px (ratio 1.6:1)"
echo ""

if [ "$VALID" = true ]; then
    echo "✓ Cover image meets KDP requirements"
    exit 0
else
    echo "✗ Cover image does NOT meet KDP requirements"
    echo ""
    echo "Suggested fixes:"
    if [ "$WIDTH" -lt 1000 ] || [ "$HEIGHT" -lt 1000 ]; then
        echo "  • Resize image to minimum 1000px on shortest side"
        echo "    Recommended: 1600 x 2560px or larger"
    fi
    if (( $(echo "$FILE_SIZE_MB > 50" | bc -l) )); then
        echo "  • Compress image to reduce file size below 50MB"
    fi
    exit 1
fi
