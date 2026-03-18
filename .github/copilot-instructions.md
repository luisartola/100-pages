# GitHub Copilot Instructions - AsciiDoc Book Publishing System

**Last Updated:** 2026-01-11  
**Version:** 2.1 (Added image tools)  
**Quick Start:** Read [QUICKSTART-AGENT.md](QUICKSTART-AGENT.md) first (2 min)

---

## 🎯 Essential Context (Read This First)

**Type:** Multi-book AsciiDoc publishing system with Docker  
**Status:** Production Ready ✅  
**Build:** `./scripts/build.sh books/mybook [pdf|epub|html|kdp]`

### Core Structure
```
books/mybook/          # Self-contained books
├── book.adoc         # Config (required)
├── chapters/         # Content
├── images/           # Assets
├── bibliography.bib  # References
└── output/           # Generated

themes/               # Shared PDF themes
scripts/              # Shared build pipeline
```

### Critical Files
- **[QUICKSTART-AGENT.md](QUICKSTART-AGENT.md)** - 30-second context
- **[RULES.md](RULES.md)** - Critical rules (MUST READ)
- **[PATTERNS.md](PATTERNS.md)** - Copy-paste examples
- **[TROUBLESHOOTING.md](TROUBLESHOOTING.md)** - Debug guide
- **[DECISIONS.md](DECISIONS.md)** - Why we chose this
- **[CONTEXT-MAP.md](CONTEXT-MAP.md)** - Navigation
- **[SESSION-SUMMARY.md](SESSION-SUMMARY.md)** - Recent work

---

## 🚨 Top 3 Critical Rules

**READ [RULES.md](RULES.md) FOR COMPLETE LIST**

### 1. Image Syntax - NO Leading Spaces
```asciidoc
# ✅ CORRECT:
image::ch01/diagram.png[Alt text]

# ❌ WRONG (treated as code block):
 image::ch01/diagram.png[Alt text]
```

### 2. Glossary Requires Manual Linking
```asciidoc
# In glossary.adoc:
[[gloss-api]]
API:: Definition

# In chapters:
The <<gloss-api,API>> provides...
```

### 3. Index Requires `:media: prepress`
```asciidoc
# In book.adoc:
ifdef::backend-pdf[]
:media: prepress          # REQUIRED
:pdf-folio-placement: physical
endif::[]
```

**See [RULES.md](RULES.md) for 5 more critical rules.**

---

## 📚 Quick Command Reference

**See [PATTERNS.md](PATTERNS.md) for complete examples.**

### Build Commands
```bash
./scripts/build.sh books/mybook          # All formats
./scripts/build.sh books/mybook pdf      # PDF only
./scripts/build.sh books/mybook kdp      # KDP package
make docker-pdf BOOK_DIR=books/mybook    # Make target
```

### Common Tasks
| Task | Prompt File |
|------|-------------|
| Create book | [prompts/new-book.prompt.md](prompts/new-book.prompt.md) |
| Add chapter | [prompts/add-chapter.prompt.md](prompts/add-chapter.prompt.md) |
| Fix images | [prompts/fix-images.prompt.md](prompts/fix-images.prompt.md) |
| Fix glossary | [prompts/fix-glossary.prompt.md](prompts/fix-glossary.prompt.md) |
| Debug build | [prompts/debug-build.prompt.md](prompts/debug-build.prompt.md) |
| Generate cover | [prompts/generate-cover.prompt.md](prompts/generate-cover.prompt.md) |

---

## 🏗️ Project Architecture

### Multi-Book Design
- Each book self-contained in `books/{name}/`
- Shared themes in `themes/`
- Shared scripts in `scripts/`
- See [DECISIONS.md](DECISIONS.md) for rationale

### Themes
- `eisvogel-inspired` - Letter 8.5×11 (default)
- `kdp-print` - Trade 5.5×8.5 (KDP only)

## 🔧 Workflow Patterns

### Creating New Book
```bash
cp -r books/minimal books/mybook
vim books/mybook/book.adoc  # Edit metadata
./scripts/build.sh books/mybook pdf
```

**See [prompts/new-book.prompt.md](prompts/new-book.prompt.md) for complete workflow.**

### Adding Chapter
```bash
cp books/mybook/chapters/chapter01.adoc books/mybook/chapters/chapter02.adoc
vim books/mybook/book.adoc  # Add: include::chapters/chapter02.adoc[]
./scripts/build.sh books/mybook pdf
```

**See [prompts/add-chapter.prompt.md](prompts/add-chapter.prompt.md) for complete workflow.**

### Debugging Build
```bash
# Check Docker:
docker ps

# Check structure:
tree -L 2 books/mybook

# Build with output:
./scripts/build.sh books/mybook pdf 2>&1 | tee build.log
```

**See [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for complete guide.**

---

## 🎨 Image Tools (NEW - 2026-01-11)

### Cover Generation
```bash
# Typography-based covers (fast, consistent):
./scripts/generate-typography-cover.sh \
    --title "My Book Title" \
    --authors "Author Name" \
    --colors elegant \
    --output books/mybook/images

# AI-enhanced covers (custom palettes):
export OPENAI_API_KEY='sk-...'
./scripts/generate-ai-cover.sh \
    --title "Book Title" \
    --authors "Author" \
    --genre programming \
    --ai \
    --output books/mybook/images
```

**Features:**
- 8 color schemes (professional, tech, warm, cool, minimalist, bold, elegant, dark)
- 4 output formats (PDF 2550×3300, EPUB 1600×2560, KDP 1650×2550, Preview 800×1280)
- Optional AI palette generation

**See [docs/cover-generation.md](../docs/cover-generation.md) for complete guide.**

### Image Cropping
```bash
# Smart center-based crop:
./scripts/crop-image.sh \
    --input photo.jpg \
    --output cropped.jpg \
    --width 1920 \
    --height 1080 \
    --quality 90

# Crop from top (for portraits):
./scripts/crop-image.sh \
    --input portrait.jpg \
    --output headshot.jpg \
    --width 800 \
    --height 800 \
    --gravity north

# Fit with padding (logos):
./scripts/crop-image.sh \
    --input logo.png \
    --output icon.jpg \
    --width 400 \
    --height 400 \
    --mode fit
```

**Features:**
- 3 modes: crop (smart crop), fit (with padding), fill (force dimensions)
- 9 gravity positions: center, north, south, east, west, NE, NW, SE, SW
- Quality control: 1-100 JPEG

**See [docs/image-cropping.md](../docs/image-cropping.md) for complete guide.**

---

## 🎨 Image Workflow (OLD)

### Basic Usage
```asciidoc
image::ch01/diagram.png[Description]
image::ch01/diagram.png[Description,600]
```

### Draw.io Integration (Docker-based)
```bash
./scripts/generate-images.sh src/diagrams books/mybook/images
```

**See [PATTERNS.md](PATTERNS.md) for complete examples.**

---

## 📖 Documentation Philosophy

### For Humans
- **README.md** - Quick overview
- **docs/** - Technical how-to
- **meta/** - Strategy & writing

### For AI Agents
- **This file** - Core context (you are here)
- **QUICKSTART-AGENT.md** - 30-second context
- **RULES.md** - Critical rules
- **PATTERNS.md** - Examples
- **TROUBLESHOOTING.md** - Debugging
- **DECISIONS.md** - Historical context

**See [CONTEXT-MAP.md](CONTEXT-MAP.md) for complete navigation.**

---

## 🤖 Agent Responsibilities

### At Start of Session
1. Read [SESSION-SUMMARY.md](SESSION-SUMMARY.md) - Recent changes
2. Read [QUICKSTART-AGENT.md](QUICKSTART-AGENT.md) - Quick context
3. Apply progressive summarization (compress sessions older than 3 days)
4. Load only relevant context for your task

### During Work
- Follow patterns in [PATTERNS.md](PATTERNS.md)
- Verify against [RULES.md](RULES.md)
- Use [prompts/](prompts/README.md) for common tasks
- Check [TROUBLESHOOTING.md](TROUBLESHOOTING.md) if stuck

### At End of Session
1. Update [SESSION-SUMMARY.md](SESSION-SUMMARY.md) with:
   - Date and what you accomplished
   - Files modified/added/deleted
   - Key decisions made
   - Issues resolved
   - Next steps
2. Compress old sessions (3+ days → bullets)
3. Update [CONTEXT-MAP.md](CONTEXT-MAP.md) if docs changed
4. Report issues to [AGENT-FEEDBACK.md](AGENT-FEEDBACK.md)

**See "Agent Responsibilities" section in old version for complete details.**

---

## 📏 File Size Limits

**CRITICAL:** Keep documentation scannable:

- **This file:** ~500 lines max
- **CONTEXT-MAP.md:** ~150 lines max
- **SESSION-SUMMARY.md:** ~300 lines max
- **QUICKSTART-AGENT.md:** ~200 lines max

**Validate with:** `.github/scripts/validate-context.sh`

---

## 🔍 Context Loading Strategy

### Task-Based Loading
```
Build issues → TROUBLESHOOTING.md + RULES.md
Add feature → PATTERNS.md + RULES.md
Fix images → RULES.md + TROUBLESHOOTING.md + prompts/fix-images.prompt.md
New book → PATTERNS.md + prompts/new-book.prompt.md
```

### Progressive Disclosure
1. **Quick (30 sec):** QUICKSTART-AGENT.md
2. **Rules (3 min):** RULES.md
3. **Task (5 min):** PATTERNS.md or prompts/
4. **Debug (as needed):** TROUBLESHOOTING.md
5. **History (optional):** DECISIONS.md

**Don't read entire context unless necessary.**

---

## 🎯 Known Issues (Safe to Ignore)

### Section Title Warnings
```
WARNING: section title out of sequence
```
**Status:** Harmless (chapter02.adoc uses `==` instead of `=`)

### Placeholder Images (chapter17)
Example diagrams in code blocks (documentation only).

**See [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for complete list.**

---

## 🚀 Quick Validation

```bash
# Validate context structure:
.github/scripts/validate-context.sh

# Check image paths:
grep -n "^ image::" books/mybook/chapters/*.adoc  # Should be empty

# Check critical settings:
grep ":media: prepress" books/mybook/book.adoc     # Should exist
grep ":imagesdir:" books/mybook/book.adoc          # Should be "images"

# Test build:
./scripts/build.sh books/mybook pdf
```

---

## 📊 User Preferences (Context)

- Spanish language comfortable
- Prefers Docker over local installation
- Values professional quality output
- Wants KDP publishing support
- Appreciates detailed documentation
- Prefers clean, minimal solutions

---

## 🔗 External Resources

### User Documentation
- **Getting started:** `docs/getting-started.md`
- **Build system:** `docs/build-system.md`
- **AsciiDoc syntax:** `docs/asciidoc-guide.md`
- **Publishing:** `docs/publishing.md`

### Author Documentation
- **Book design:** `meta/book-design.md`
- **Writing guide:** `meta/writing-guide.md`
- **Publishing flow:** `meta/publishing-flow.md`

---

## 🎓 Learning Path

### New Agent (First Session)
1. Read QUICKSTART-AGENT.md (2 min)
2. Read RULES.md (3 min)
3. Scan CONTEXT-MAP.md (1 min)
4. Check SESSION-SUMMARY.md (1 min)
5. Start working (load specific docs as needed)

### Common Task (Ongoing)
1. Check SESSION-SUMMARY.md for recent changes
2. Load task-specific prompt from `prompts/`
3. Read only referenced context docs
4. Update SESSION-SUMMARY.md when done

### Deep Dive (Optional)
1. Read DECISIONS.md for historical context
2. Read complete PATTERNS.md for all examples
3. Read complete TROUBLESHOOTING.md for edge cases

---

## 📝 Critical book.adoc Attributes

```asciidoc
:doctype: book
:toc: left
:toclevels: 3
:sectnums:
:icons: font
:source-highlighter: rouge
:imagesdir: images              # CRITICAL
:bibtex-file: bibliography.bib
:stem:
:!figure-caption:

# PDF-specific (CRITICAL for index):
ifdef::backend-pdf[]
:media: prepress                # Required for index
:pdf-folio-placement: physical
endif::[]
```

**See [RULES.md](RULES.md) for complete attribute list.**

---

## 🔄 Version History

### Version 2.0 (2026-01-07)
- **Refactored:** Split into focused documents
- **Added:** QUICKSTART, RULES, PATTERNS, TROUBLESHOOTING, DECISIONS
- **Reduced:** Core instructions from 913 → ~450 lines
- **Improved:** Context loading strategy

### Version 1.0 (2026-01-05)
- Initial multi-agent support
- Progressive summarization
- Multi-book structure

**See snapshots/ for historical versions.**

---

## 📚 Complete Documentation Index

```
.github/
├── copilot-instructions.md      ← YOU ARE HERE (core context, v2.1)
├── QUICKSTART-AGENT.md          # 30-second quick start
├── RULES.md                     # Critical rules (must read)
├── PATTERNS.md                  # Copy-paste examples
├── TROUBLESHOOTING.md           # Debug guide
├── DECISIONS.md                 # Why we chose this
├── CONTEXT-MAP.md               # Navigation map
├── SESSION-SUMMARY.md           # Recent work
├── AGENT-FEEDBACK.md            # Report doc issues
├── prompts/                     # Task-specific workflows
│   ├── new-book.prompt.md
│   ├── add-chapter.prompt.md
│   ├── fix-images.prompt.md
│   ├── fix-glossary.prompt.md
│   ├── debug-build.prompt.md
│   └── generate-cover.prompt.md # NEW: Cover generation
├── scripts/
│   └── validate-context.sh      # Validate doc health
└── snapshots/                   # Historical versions
    └── 2026-01-07-pre-refactor.md
```

---

## 🎯 Remember

1. **Load only what you need** - Don't read entire context
2. **Check SESSION-SUMMARY.md first** - Know recent changes
3. **Use prompts/** - Pre-configured workflows
4. **Validate rules** - Check RULES.md before building
5. **Update session summary** - At end of work
6. **Report issues** - Use AGENT-FEEDBACK.md

---

**Questions? Check [CONTEXT-MAP.md](CONTEXT-MAP.md) for navigation.**
