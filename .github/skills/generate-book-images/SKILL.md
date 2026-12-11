---
name: generate-book-images
description: Generate standardized PNG images from .drawio diagram sources for book publishing using generate-images.sh
allowed-tools: Bash
---

# Generate Book Images Skill

Convert all `.drawio` diagram sources into standardized PNG images ready for book publishing (PDF, EPUB, HTML).

## When to use

Use this skill when:
- The user asks to generate, regenerate, or update images for a book
- New `.drawio` files have been added and need PNG export
- The user wants to ensure all diagrams have consistent format/quality

## How it works

Run the `generate-images.sh` script which:
1. Finds all `.drawio` files in the source directory
2. Exports each to `.drawio.png` with standardized settings
3. Validates output dimensions (minimum 500px)
4. Keeps both `.drawio` (source) and `.drawio.png` (output)

## Command

```bash
./scripts/generate-images.sh <source-dir> [output-dir] [options]
```

### Default usage (source and output in same directory)

```bash
./scripts/generate-images.sh books/self-publishing/diagrams
```

### Output to a different directory

```bash
./scripts/generate-images.sh books/self-publishing/diagrams books/self-publishing/images
```

## Standardized export settings

These defaults are defined in the script and match [STYLE-GUIDE.md](../drawio-diagram-generator/STYLE-GUIDE.md):

| Setting | Default | Flag |
|---------|---------|------|
| Scale | 2× | `--scale N` |
| Border | 20px | `--border N` |
| Format | png | `--format FMT` |
| Min dimension | 500px | (validation only) |

## Options

| Flag | Description |
|------|-------------|
| `--scale N` | Export scale factor (default: 2) |
| `--border N` | Border in pixels (default: 20) |
| `--format FMT` | Output format: `png`, `svg` (default: `png`) |
| `--docker` | Force Docker mode even if local draw.io is available |
| `--dry-run` | Show what would be done without exporting |

## Export modes

The script auto-detects the best available tool:

1. **Local CLI** (preferred): `/Applications/draw.io.app/Contents/MacOS/draw.io` on macOS, or `drawio` on PATH
2. **Docker** (fallback): uses `rlespinasse/drawio-export:latest` — requires Docker running

## Output naming

Input: `my-diagram.drawio`
Output: `my-diagram.drawio.png`

The `.drawio.png` double extension signals the PNG contains the embedded diagram XML, so it remains editable in draw.io.

## Validation

After export, the script checks:
- File exists and is valid PNG
- Dimensions are ≥ 500px (warns if below)
- Reports dimensions and file size for each image

## Example output

```
════════════════════════════════════════════════════
  Draw.io Image Generation
════════════════════════════════════════════════════
Source:  books/self-publishing/diagrams
Output:  books/self-publishing/diagrams
Format:  png
Scale:   2×
Border:  20px

Mode: Local CLI (/Applications/draw.io.app/Contents/MacOS/draw.io)

  → my-diagram.drawio
    ✓  1906 x 1264 (172K)

════════════════════════════════════════════════════
  ✓ Exported: 1 files
  Scale: 2× | Border: 20px | Format: png
════════════════════════════════════════════════════
```

## Important rules

- **NEVER delete `.drawio` source files** — always keep both `.drawio` and `.drawio.png`
- **Use the script** instead of manual draw.io export to ensure consistent settings
- **Diagrams are created** with the [drawio skill](../drawio-diagram-generator/SKILL.md) — this skill only handles the export step
- **Style consistency** is defined in [STYLE-GUIDE.md](../drawio-diagram-generator/STYLE-GUIDE.md)

