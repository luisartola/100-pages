# Draw.io Diagram Style Guide

**Purpose:** Consistent visual language across all diagrams in this project.  
**Status:** Active — apply to ALL generated diagrams.

---

## 🎨 Color Palette

### Module / Component Boxes
| Role | Fill | Stroke | Use |
|------|------|--------|-----|
| **Default module** | `#dae8fc` | `#6c8ebf` | Any standard module/component |
| **Highlighted (attention/change)** | `#fff2cc` | `#d6b656` | Module being changed, replaced, or discussed |
| **Highlighted (danger/problem)** | `#f8cecc` | `#b85450` | Use sparingly - only for actual errors or critical failures |
| **Highlighted (success/good)** | `#d5e8d4` | `#82b366` | Module that is easy to delete, well-designed, new version |
| **Neutral/infrastructure** | `#f5f5f5` | `#666666` | Background containers, infrastructure |

### Background Areas
| Role | Fill | Stroke | Opacity |
|------|------|--------|---------|
| **Negative scenario** | `#fff2cc` | `#d6b656` | 40 |
| **Positive scenario** | `#d5e8d4` | `#82b366` | 40 |
| **Neutral area** | `#f5f5f5` | `#666666` | 30 |

### Edges / Arrows
| Role | Color | Width | Style |
|------|-------|-------|-------|
| **Dependency (coupled)** | `#d6b656` | 1 | solid |
| **Dependency (problem)** | `#b85450` | 2 | solid (use sparingly) |
| **Dependency (healthy)** | `#82b366` | 2 | solid |
| **Weak/optional dependency** | `#6c8ebf` | 1 | dashed |
| **Neutral flow** | `#999999` | 1 | solid |

### Text
| Role | Color | Font Size | Font Style |
|------|-------|-----------|------------|
| **Diagram title** | `#333333` | 22 | bold (fontStyle=1) |
| **Section title** | Same as section stroke | 16 | bold |
| **Annotation (warning)** | `#b85450` | 13 | bold+italic (fontStyle=5) |
| **Annotation (success)** | `#82b366` | 13 | bold+italic (fontStyle=5) |
| **Bottom insight/conclusion** | `#333333` | 14 | bold |

---

## 📦 Module Shape Standard

All modules use this base style:

```
rounded=1;whiteSpace=wrap;fontSize=13;fontStyle=1;
```

Plus the fill/stroke from the palette above. Fixed size: **120×60**.

---

## 🔗 Edge Standard

All edges use:

```
edgeStyle=orthogonalEdgeStyle;rounded=1;
```

Plus color/width/dashed from the palette above.

---

## 📐 Layout Rules

- **Grid alignment:** all coordinates in multiples of 10
- **Horizontal spacing between modules:** 240px (center to center)
- **Vertical spacing between rows:** 160px (center to center)
- **Background area padding:** 40px around contained elements
- **Border around export:** 20px (`-b 20`)
- **Export scale:** 2× (`-s 2`)
- **Text line spacing:** min 25px between text baselines to prevent overlap
- **Use divider lines** (`line;strokeColor=#cccccc`) to separate diagram zones
- **Red sparingly:** prefer amber/orange (`#d6b656`) for "attention". Reserve red (`#b85450`) only for actual errors

---

## 🔢 Sequences and Multi-Step Diagrams

When a diagram shows a **sequence, comparison, or progression** (e.g., before/after, good/bad, steps 1-2-3):

### Rule: One image per step

- Generate **separate `.drawio` and `.png` files** for each step
- Naming: `{name}-step1.drawio.png`, `{name}-step2.drawio.png` (or `-before`/`-after`, `-bad`/`-good`)
- Each image is self-contained with its own title and background area
- Do NOT combine multiple scenarios into one wide image

### Sizing for single-step images

- Canvas: **800×600** for a single scenario
- `pageWidth="800" pageHeight="600"` in mxGraphModel
- Modules centered within the canvas

### Example naming

```
easy-to-delete-bad.drawio.png     # Alto acoplamiento
easy-to-delete-good.drawio.png    # Bajo acoplamiento

deploy-step1.drawio.png           # Before
deploy-step2.drawio.png           # After
deploy-step3.drawio.png           # Final state
```

---

## 🏗️ Background Containers

Since CLI export breaks with `parent="containerId"`, simulate containers with:

1. A large rounded rectangle as background (low opacity)
2. A text label positioned at the top of that rectangle
3. All child elements use `parent="1"` with absolute coordinates inside the background area

---

## ✅ Checklist for Every Diagram

- [ ] Uses colors from the palette above
- [ ] Modules are 120×60, rounded, bold label
- [ ] Edges use orthogonalEdgeStyle with rounded=1
- [ ] Grid-aligned coordinates (multiples of 10)
- [ ] Multi-step → separate images (one per step)
- [ ] Written via Python script (not heredoc/IDE tool)
- [ ] Both `.drawio` and `.drawio.png` files kept (NEVER delete the .drawio source)
- [ ] Export verified: dimensions > 500px
- [ ] No swimlane/group parent nesting (CLI compat)
- [ ] No HTML entities in value attributes

