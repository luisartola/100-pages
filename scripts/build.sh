#!/bin/bash
# Multi-book build script for Docker
# Supports building books in multiple formats including KDP packages

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
FORMAT="all"
THEME=${THEME:-eisvogel-inspired}

# Help function
show_help() {
    echo "Multi-Book Build Script"
    echo ""
    echo "Usage: $0 <book-directory> [format]"
    echo ""
    echo "Arguments:"
    echo "  book-directory    Path to book (e.g., books/self-publishing)"
    echo "  format            Output format (optional, default: all)"
    echo ""
    echo "Formats:"
    echo "  all               Build PDF, EPUB, HTML, and KDP package (default)"
    echo "  pdf               Build PDF only"
    echo "  epub              Build EPUB only"
    echo "  html              Build HTML only"
    echo "  kdp               Build KDP package (EPUB + Print PDF + README)"
    echo ""
    echo "Examples:"
    echo "  $0 books/self-publishing"
    echo "  $0 books/self-publishing pdf"
    echo "  $0 books/self-publishing kdp"
    echo "  $0 books/self-publishing all"
    echo ""
    echo "Environment Variables:"
    echo "  THEME             Theme to use (default: eisvogel-inspired)"
    echo ""
    echo "Available books:"
    ls -1 books/ 2>/dev/null | sed 's/^/  books\//' || echo "  (no books found)"
    echo ""
}

# Check arguments
if [ -z "$1" ] || [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
    show_help
    exit 0
fi

BOOK_DIR="$1"
if [ -n "$2" ]; then
    FORMAT="$2"
fi

# Validate book directory exists
if [ ! -d "$BOOK_DIR" ]; then
    echo -e "${YELLOW}Error:${NC} Book directory '$BOOK_DIR' not found"
    exit 1
fi

# Validate book.adoc exists
if [ ! -f "$BOOK_DIR/book.adoc" ]; then
    echo -e "${YELLOW}Error:${NC} book.adoc not found in '$BOOK_DIR'"
    exit 1
fi

# Get absolute path to themes directory
THEMES_DIR="$(cd themes && pwd)"

# Print header
echo "════════════════════════════════════════════════════"
echo "  Building Book: $BOOK_DIR"
echo "  Format: $FORMAT"
echo "  Theme: $THEME"
echo "════════════════════════════════════════════════════"
echo ""

# Build Docker image if it doesn't exist
echo -e "${BLUE}→${NC} Building Docker image..."
docker compose build --quiet

# Create output directory
mkdir -p "$BOOK_DIR/output"

# Build functions
build_pdf() {
    echo -e "${BLUE}→${NC} Building PDF with $THEME theme..."
    docker compose run --rm -v "$THEMES_DIR:/themes:ro" asciidoctor bash -c "cd /documents/$BOOK_DIR && asciidoctor-pdf \
        -r asciidoctor-bibtex \
        -r asciidoctor-diagram \
        -a pdf-theme=$THEME \
        -a pdf-themesdir=/themes \
        -o output/book.pdf \
        book.adoc"
    
    if [ -f "$BOOK_DIR/output/book.pdf" ]; then
        PDF_SIZE=$(du -h "$BOOK_DIR/output/book.pdf" | cut -f1)
        echo -e "  ${GREEN}✓${NC} PDF created: $PDF_SIZE"
        return 0
    else
        echo -e "  ${YELLOW}!${NC} PDF build failed"
        return 1
    fi
}

build_epub() {
    echo -e "${BLUE}→${NC} Building EPUB..."
    docker compose run --rm asciidoctor bash -c "cd /documents/$BOOK_DIR && asciidoctor-epub3 \
        -r asciidoctor-bibtex \
        -r asciidoctor-diagram \
        -D output \
        book.adoc"
    
    if [ -f "$BOOK_DIR/output/book.epub" ]; then
        EPUB_SIZE=$(du -h "$BOOK_DIR/output/book.epub" | cut -f1)
        echo -e "  ${GREEN}✓${NC} EPUB created: $EPUB_SIZE"
        return 0
    else
        echo -e "  ${YELLOW}!${NC} EPUB build failed"
        return 1
    fi
}

build_html() {
    echo -e "${BLUE}→${NC} Building HTML..."
    docker compose run --rm asciidoctor bash -c "cd /documents/$BOOK_DIR && asciidoctor \
        -r asciidoctor-bibtex \
        -r asciidoctor-diagram \
        -D output \
        -o book.html \
        book.adoc"
    
    if [ -f "$BOOK_DIR/output/book.html" ]; then
        HTML_SIZE=$(du -h "$BOOK_DIR/output/book.html" | cut -f1)
        echo -e "  ${GREEN}✓${NC} HTML created: $HTML_SIZE"
        return 0
    else
        echo -e "  ${YELLOW}!${NC} HTML build failed"
        return 1
    fi
}

build_kdp_package() {
    echo ""
    echo "════════════════════════════════════════════════════"
    echo "  Building KDP Package"
    echo "════════════════════════════════════════════════════"
    echo ""
    
    # Create KDP package directory
    KDP_DIR="$BOOK_DIR/output/kdp-package"
    mkdir -p "$KDP_DIR"
    
    # Build EPUB for Kindle
    echo -e "${BLUE}→${NC} Building EPUB for Kindle eBook..."
    build_epub
    
    if [ -f "$BOOK_DIR/output/book.epub" ]; then
        cp "$BOOK_DIR/output/book.epub" "$KDP_DIR/book-kindle.epub"
        EPUB_SIZE=$(du -h "$KDP_DIR/book-kindle.epub" | cut -f1)
        echo -e "  ${GREEN}✓${NC} Kindle EPUB: $EPUB_SIZE"
    fi
    
    # Build Print PDF
    echo ""
    echo -e "${BLUE}→${NC} Building Print PDF (5.5×8.5 KDP format)..."
    docker compose run --rm -v "$THEMES_DIR:/themes:ro" asciidoctor bash -c "cd /documents/$BOOK_DIR && asciidoctor-pdf \
        -r asciidoctor-bibtex \
        -r asciidoctor-diagram \
        -a pdf-theme=kdp-print \
        -a pdf-themesdir=/themes \
        -a front-cover-image! \
        -o output/book-print.pdf \
        book.adoc"
    
    if [ -f "$BOOK_DIR/output/book-print.pdf" ]; then
        cp "$BOOK_DIR/output/book-print.pdf" "$KDP_DIR/book-print-5.5x8.5.pdf"
        PDF_SIZE=$(du -h "$KDP_DIR/book-print-5.5x8.5.pdf" | cut -f1)
        echo -e "  ${GREEN}✓${NC} Print PDF: $PDF_SIZE"
    fi
    
    # Copy and validate cover if exists
    echo ""
    if [ -f "$BOOK_DIR/images/cover.jpg" ]; then
        cp "$BOOK_DIR/images/cover.jpg" "$KDP_DIR/"
        COVER_SIZE=$(du -h "$KDP_DIR/cover.jpg" | cut -f1)
        echo -e "${GREEN}✓${NC} Cover image: $COVER_SIZE"
        
        # Validate cover meets KDP requirements (runs inside Docker)
        echo ""
        echo -e "${BLUE}→${NC} Validating cover against KDP requirements..."
        if [ -f "scripts/validate-kdp-cover.sh" ]; then
            if docker compose run --rm asciidoctor bash /documents/scripts/validate-kdp-cover.sh "/documents/$KDP_DIR/cover.jpg"; then
                echo -e "  ${GREEN}✓${NC} Cover meets KDP requirements"
            else
                echo -e "  ${YELLOW}!${NC} Cover validation warnings - review above"
            fi
        fi
    elif [ -f "$BOOK_DIR/images/cover.png" ]; then
        cp "$BOOK_DIR/images/cover.png" "$KDP_DIR/"
        COVER_SIZE=$(du -h "$KDP_DIR/cover.png" | cut -f1)
        echo -e "${GREEN}✓${NC} Cover image: $COVER_SIZE"
        
        # Validate cover meets KDP requirements (runs inside Docker)
        echo ""
        echo -e "${BLUE}→${NC} Validating cover against KDP requirements..."
        if [ -f "scripts/validate-kdp-cover.sh" ]; then
            if docker compose run --rm asciidoctor bash /documents/scripts/validate-kdp-cover.sh "/documents/$KDP_DIR/cover.png"; then
                echo -e "  ${GREEN}✓${NC} Cover meets KDP requirements"
            else
                echo -e "  ${YELLOW}!${NC} Cover validation warnings - review above"
            fi
        fi
    else
        echo -e "${YELLOW}!${NC} No cover image found in $BOOK_DIR/images/"
        echo "  Create a cover image (1600×2560 px minimum)"
        echo "  Recommended formats: JPEG or TIFF"
    fi
    
    # Create README
    cat > "$KDP_DIR/README.txt" << 'KDPREADME'
KDP PUBLISHING PACKAGE
======================

This package contains all files needed for Kindle Direct Publishing.

Files Included:
---------------

1. book-kindle.epub
   - For Kindle eBook publishing
   - Upload to KDP eBook section
   - Validated and optimized for Kindle

2. book-print-5.5x8.5.pdf
   - For KDP Print (paperback)
   - 5.5" × 8.5" trim size (standard)
   - Upload to KDP Paperback section

3. cover.jpg (if available)
   - Cover image for your book
   - Minimum 1600×2560 pixels

Next Steps:
-----------

1. TEST YOUR EBOOK:
   - Download Kindle Previewer: https://kdp.amazon.com/en_US/help/topic/G202131170
   - Test book-kindle.epub
   - Check formatting, images, table of contents

2. UPLOAD TO KDP:
   - Go to: https://kdp.amazon.com
   - Create new eBook and/or Paperback
   - Upload files and set pricing
   - Preview and publish

Good luck with your publication! 🚀
KDPREADME
    
    echo ""
    echo -e "${GREEN}✓${NC} KDP README created"
    
    # Summary
    echo ""
    echo "════════════════════════════════════════════════════"
    echo "  KDP Package Summary"
    echo "════════════════════════════════════════════════════"
    [ -f "$KDP_DIR/book-kindle.epub" ] && echo -e "${GREEN}✓${NC} Kindle eBook:  $KDP_DIR/book-kindle.epub"
    [ -f "$KDP_DIR/book-print-5.5x8.5.pdf" ] && echo -e "${GREEN}✓${NC} Print Book:    $KDP_DIR/book-print-5.5x8.5.pdf"
    [ -f "$KDP_DIR/cover.jpg" ] && echo -e "${GREEN}✓${NC} Cover Image:   $KDP_DIR/cover.jpg" || echo -e "${YELLOW}!${NC} Cover Image:   Not found"
    echo ""
    echo "Package location: $KDP_DIR/"
    echo ""
}

# Execute builds based on format
case "$FORMAT" in
    pdf)
        build_pdf
        echo ""
        echo -e "${GREEN}✓${NC} PDF build complete!"
        echo "  Output: $BOOK_DIR/output/book.pdf"
        ;;
    
    epub)
        build_epub
        echo ""
        echo -e "${GREEN}✓${NC} EPUB build complete!"
        echo "  Output: $BOOK_DIR/output/book.epub"
        ;;
    
    html)
        build_html
        echo ""
        echo -e "${GREEN}✓${NC} HTML build complete!"
        echo "  Output: $BOOK_DIR/output/book.html"
        ;;
    
    kdp)
        build_kdp_package
        ;;
    
    all)
        build_pdf
        echo ""
        build_epub
        echo ""
        build_html
        echo ""
        build_kdp_package
        echo ""
        echo -e "${GREEN}✓${NC} Build complete!"
        echo "  PDF:  $BOOK_DIR/output/book.pdf"
        echo "  EPUB: $BOOK_DIR/output/book.epub"
        echo "  HTML: $BOOK_DIR/output/book.html"
        echo "  KDP:  $BOOK_DIR/output/kdp-package/"
        echo ""
        ;;
    
    *)
        echo -e "${YELLOW}Error:${NC} Unknown format '$FORMAT'"
        echo "Valid formats: all, pdf, epub, html, kdp"
        echo "Run '$0 --help' for more information"
        exit 1
        ;;
esac
