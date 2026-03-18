# AsciiDoc Book Publishing System

- ...


## 📚 Creating a New Book

```bash
# 1. Create book directory
mkdir -p books/mybook/{chapters,images}

# 2. Copy template files
cp books/self-publishing/book.adoc books/mybook/
cp books/self-publishing/bibliography.bib books/mybook/
cp books/self-publishing/glossary.adoc books/mybook/

# 3. Edit your content
# - Edit books/mybook/book.adoc (title, author, etc.)
# - Create chapters in books/mybook/chapters/
# - Add images to books/mybook/images/

# 4. Build your book
./scripts/build.sh books/mybook
```

## 🛠️ Build Commands

### Main Build Script

```bash
# Show help
./scripts/build.sh --help

# Build all formats (PDF + EPUB + HTML) - default
./scripts/build.sh books/self-publishing
./scripts/build.sh books/self-publishing all

# Build specific format
./scripts/build.sh books/self-publishing pdf      # PDF only
./scripts/build.sh books/self-publishing epub     # EPUB only
./scripts/build.sh books/self-publishing html     # HTML only
./scripts/build.sh books/self-publishing kdp      # KDP package

# With custom theme
THEME=eisvogel-inspired ./scripts/build.sh books/self-publishing pdf
```

### Using Make

```bash
# Build individual formats (default: books/self-publishing)
make docker-pdf                          # PDF
make docker-html                         # HTML
make docker-epub                         # EPUB
make docker-kdp                          # KDP package
make docker-all-formats                  # All formats

# Build different book
make docker-pdf BOOK_DIR=books/cocotero

# Clean outputs
make clean BOOK_DIR=books/self-publishing

# See all commands
make help
```


### Docker-based Draw-io Image Generation

The system uses `rlespinasse/drawio-export:latest` Docker image automatically - no local Draw.io CLI installation needed:

```bash
# Script automatically uses Docker
./scripts/generate-images.sh src/diagrams books/mybook/images

# Behind the scenes, it:
# 1. Pulls rlespinasse/drawio-export:latest if needed
# 2. Exports .drawio files to SVG and PNG
# 3. Handles multi-page exports (removes -Page-1 suffixes)
# 4. Generates optimized versions for print and web
```

## Kindle Direct Publishing (KDP)

```bash
# Build complete KDP package
./scripts/build.sh books/self-publishing kdp

# Or with make
make docker-kdp BOOK_DIR=books/self-publishing

# Output:
# books/self-publishing/output/kdp-package/book-kindle.epub
# books/self-publishing/output/kdp-package/book-print-5.5x8.5.pdf
# books/self-publishing/output/kdp-package/README.txt

# Upload files to https://kdp.amazon.com
```

## 📁 Project Structure

```
book/
├── books/                          # 📚 Your books (self-contained)
│   └── self-publishing/                  # Example book
│       ├── book.adoc               # Book configuration
│       ├── chapters/               # Chapter files
│       ├── images/                 # Book images
│       ├── bibliography.bib        # References
│       ├── glossary.adoc           # Glossary terms
│       └── output/                 # Generated files
├── themes/                         # 🎨 Shared themes
│   └── eisvogel-inspired-theme.yml # Professional theme
├── scripts/                        # 🔧 Build pipeline
│   ├── build.sh                    # Main build script
│   └── optimize-images.sh          # Image optimizer
├── .github/                        # 📖 Copilot context
│   ├── copilot-instructions.md     # Agent instructions
│   └── copilot-workspace.md        # Current state
├── Dockerfile                      # Docker image
├── docker-compose.yml              # Docker setup
├── Makefile                        # Build automation
└── README.md                       # This file
```

## 🎨 Professional Theme

### Eisvogel-Inspired Theme

Professional theme inspired by the [Eisvogel Pandoc LaTeX template](https://github.com/Wandmalfarbe/pandoc-latex-template):

- ✅ **Colored Admonitions** - NOTE (blue), TIP (green), WARNING (red), IMPORTANT (orange), CAUTION (dark orange)
- ✅ **Professional Code Blocks** - Syntax highlighting with borders and background
- ✅ **Clean Typography** - DejaVu fonts for excellent readability
- ✅ **Enhanced Tables** - Colored headers with alternating row stripes
- ✅ **Book Layout** - Proper margins, headers, and footers
- ✅ **Styled Quotes** - Left border accent with a subtle background

### Customize Theme

```bash
# Copy and modify the theme
cp themes/eisvogel-inspired-theme.yml themes/my-theme.yml
# Edit themes/my-theme.yml

# Build with custom theme
THEME=my-theme ./scripts/build.sh books/mybook
```

