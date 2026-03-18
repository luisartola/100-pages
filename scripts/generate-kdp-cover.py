#!/usr/bin/env python3
"""
Generate a typography-based KDP cover PDF for "Tus 100 páginas".

Dimensions derived from KDP template:
  PAPERBACK_5.500x8.500_100_STANDARD_WHITE_es_ES
  Total: 826 x 630 pts (11.472 x 8.75 inches)
  Bleed: 0.125" (9 pts) per side
  Spine: ~16 pts (0.222") for 100 pages white standard
  Front/Back trim: 5.5 x 8.5 inches each
"""

import os
import sys
from reportlab.lib.units import inch, mm
from reportlab.lib.colors import HexColor, white, black
from reportlab.pdfgen import canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.pagesizes import landscape

# ─── Dimensions (from KDP template analysis) ───────────────────────────
PAGE_WIDTH = 826    # pts total width
PAGE_HEIGHT = 630   # pts total height (landscape: width > height because it's a spread)
# Wait - KDP template is 826 wide x 630 tall. Since the book is 5.5x8.5 (portrait),
# the spread is wider than tall. But 826 x 630 means the height is 630 = 8.75" and
# width is 826 = 11.47". So the cover is landscape (spread).

BLEED = 0.125 * 72  # 9 pts
TRIM_W = 5.5 * 72   # 396 pts - each cover panel
TRIM_H = 8.5 * 72   # 612 pts
SPINE_W = PAGE_WIDTH - 2 * TRIM_W - 2 * BLEED  # ~16 pts

# Safe margins (keep text away from trim edges)
SAFE_MARGIN = 0.375 * 72  # 27 pts from trim edge

# ─── Layout zones ──────────────────────────────────────────────────────
# Back cover: left side
BACK_TRIM_X = BLEED                          # 9
BACK_SAFE_X = BACK_TRIM_X + SAFE_MARGIN      # 36
BACK_SAFE_W = TRIM_W - 2 * SAFE_MARGIN       # 342

# Spine
SPINE_X = BLEED + TRIM_W                     # 405

# Front cover: right side
FRONT_TRIM_X = SPINE_X + SPINE_W             # ~421
FRONT_SAFE_X = FRONT_TRIM_X + SAFE_MARGIN    # ~448
FRONT_SAFE_W = TRIM_W - 2 * SAFE_MARGIN      # 342
FRONT_CENTER_X = FRONT_TRIM_X + TRIM_W / 2   # ~619

# Vertical zones
TOP_TRIM_Y = PAGE_HEIGHT - BLEED             # 621
BOT_TRIM_Y = BLEED                           # 9
SAFE_TOP_Y = TOP_TRIM_Y - SAFE_MARGIN        # 594
SAFE_BOT_Y = BOT_TRIM_Y + SAFE_MARGIN        # 36
SAFE_H = SAFE_TOP_Y - SAFE_BOT_Y             # 558

# ─── Colors ─────────────────────────────────────────────────────────────
BG_COLOR = HexColor("#1B1F3B")         # Deep navy
ACCENT_COLOR = HexColor("#E8A838")     # Warm gold
TEXT_LIGHT = HexColor("#F5F0E8")       # Warm white
TEXT_DIM = HexColor("#9B97B0")         # Muted lavender
SPINE_BG = HexColor("#151833")         # Slightly darker navy
RULE_COLOR = HexColor("#E8A838")       # Gold rules

# ─── Font Setup ─────────────────────────────────────────────────────────
FONT_DIR = "/tmp/cover-fonts"

def register_fonts():
    """Register Google Fonts for use in the PDF."""
    pdfmetrics.registerFont(TTFont("Playfair", os.path.join(FONT_DIR, "PlayfairDisplay.ttf")))
    pdfmetrics.registerFont(TTFont("Playfair-Italic", os.path.join(FONT_DIR, "PlayfairDisplay-Italic.ttf")))
    pdfmetrics.registerFont(TTFont("Lato", os.path.join(FONT_DIR, "Lato-Regular.ttf")))
    pdfmetrics.registerFont(TTFont("Lato-Italic", os.path.join(FONT_DIR, "Lato-RegularItalic.ttf")))


def draw_background(c):
    """Full bleed background color."""
    c.setFillColor(BG_COLOR)
    c.rect(0, 0, PAGE_WIDTH, PAGE_HEIGHT, fill=1, stroke=0)


def draw_decorative_elements(c):
    """Subtle geometric decorations."""
    # Top gold rule on front cover
    c.setStrokeColor(ACCENT_COLOR)
    c.setLineWidth(2)
    rule_y = SAFE_TOP_Y - 10
    c.line(FRONT_SAFE_X + 40, rule_y, FRONT_SAFE_X + FRONT_SAFE_W - 40, rule_y)

    # Bottom gold rule on front cover
    rule_y = SAFE_BOT_Y + 60
    c.line(FRONT_SAFE_X + 40, rule_y, FRONT_SAFE_X + FRONT_SAFE_W - 40, rule_y)

    # Small decorative diamond at top center of front cover
    cx = FRONT_CENTER_X
    cy = SAFE_TOP_Y - 10
    sz = 4
    c.setFillColor(ACCENT_COLOR)
    p = c.beginPath()
    p.moveTo(cx, cy + sz)
    p.lineTo(cx + sz, cy)
    p.lineTo(cx, cy - sz)
    p.lineTo(cx - sz, cy)
    p.close()
    c.drawPath(p, fill=1, stroke=0)

    # Corner accent lines (top-left and bottom-right of front cover)
    c.setStrokeColor(ACCENT_COLOR)
    c.setLineWidth(0.5)
    # Top-left corner
    corner_len = 30
    tlx = FRONT_SAFE_X + 10
    tly = SAFE_TOP_Y - 25
    c.line(tlx, tly, tlx + corner_len, tly)
    c.line(tlx, tly, tlx, tly - corner_len)
    # Bottom-right corner
    brx = FRONT_SAFE_X + FRONT_SAFE_W - 10
    bry = SAFE_BOT_Y + 70
    c.line(brx, bry, brx - corner_len, bry)
    c.line(brx, bry, brx, bry + corner_len)

    # Subtle dots pattern on back cover (top area)
    c.setFillColor(HexColor("#252A50"))
    for row in range(8):
        for col in range(12):
            dx = BACK_SAFE_X + 20 + col * 28
            dy = SAFE_TOP_Y - 30 - row * 28
            if dx < BACK_SAFE_X + BACK_SAFE_W - 10:
                c.circle(dx, dy, 1.2, fill=1, stroke=0)


def draw_front_cover(c):
    """Front cover: title, subtitle, author."""
    cx = FRONT_CENTER_X

    # ─── Number "100" as large decorative background element ───
    c.saveState()
    c.setFillColor(HexColor("#222759"))  # Slightly lighter than bg
    c.setFont("Playfair", 180)
    c.drawCentredString(cx, PAGE_HEIGHT / 2 - 30, "100")
    c.restoreState()

    # ─── Main title: "Tus 100 páginas" ───
    y = SAFE_TOP_Y - 80
    c.setFillColor(ACCENT_COLOR)
    c.setFont("Playfair", 14)
    c.drawCentredString(cx, y + 40, "— GUÍA PRÁCTICA —")

    c.setFillColor(TEXT_LIGHT)
    c.setFont("Playfair", 44)
    c.drawCentredString(cx, y, "Tus")

    y -= 52
    c.setFont("Playfair", 52)
    c.drawCentredString(cx, y, "100")

    y -= 52
    c.setFont("Playfair", 42)
    c.drawCentredString(cx, y, "páginas")

    # ─── Gold separator ───
    y -= 25
    c.setStrokeColor(ACCENT_COLOR)
    c.setLineWidth(1.5)
    c.line(cx - 60, y, cx + 60, y)

    # Small diamond in center of separator
    c.setFillColor(ACCENT_COLOR)
    p = c.beginPath()
    p.moveTo(cx, y + 3)
    p.lineTo(cx + 3, y)
    p.lineTo(cx, y - 3)
    p.lineTo(cx - 3, y)
    p.close()
    c.drawPath(p, fill=1, stroke=0)

    # ─── Subtitle ───
    y -= 35
    c.setFillColor(TEXT_LIGHT)
    c.setFont("Lato", 13)
    c.drawCentredString(cx, y, "Autopublica por el placer de escribir")
    y -= 18
    c.drawCentredString(cx, y, "sin el dolor de configurar")

    # ─── Tagline ───
    y -= 40
    c.setFillColor(TEXT_DIM)
    c.setFont("Lato-Italic", 10)
    c.drawCentredString(cx, y, "AsciiDoc · Docker · KDP")
    y -= 14
    c.drawCentredString(cx, y, "Del manuscrito al libro publicado")

    # ─── Author ───
    author_y = SAFE_BOT_Y + 85
    c.setStrokeColor(ACCENT_COLOR)
    c.setLineWidth(0.8)
    c.line(cx - 40, author_y + 22, cx + 40, author_y + 22)

    c.setFillColor(ACCENT_COLOR)
    c.setFont("Lato", 10)
    c.drawCentredString(cx, author_y + 30, "✦")

    c.setFillColor(TEXT_LIGHT)
    c.setFont("Playfair", 18)
    c.drawCentredString(cx, author_y, "Luis Artola")

    c.setFillColor(TEXT_DIM)
    c.setFont("Lato", 9)
    c.drawCentredString(cx, author_y - 16, "PRIMERA EDICIÓN")


def draw_spine(c):
    """Spine with title and author (rotated text)."""
    # Spine background (slightly darker)
    c.setFillColor(SPINE_BG)
    c.rect(SPINE_X, 0, SPINE_W, PAGE_HEIGHT, fill=1, stroke=0)

    # Spine text (rotated 90° - bottom to top)
    c.saveState()
    spine_center_x = SPINE_X + SPINE_W / 2

    # Title on spine (reading bottom to top)
    c.translate(spine_center_x, PAGE_HEIGHT / 2 + 40)
    c.rotate(90)
    c.setFillColor(TEXT_LIGHT)
    c.setFont("Playfair", 7)
    c.drawCentredString(0, -2.5, "Tus 100 páginas")
    c.restoreState()

    # Author on spine
    c.saveState()
    c.translate(spine_center_x, BLEED + 50)
    c.rotate(90)
    c.setFillColor(TEXT_DIM)
    c.setFont("Lato", 5.5)
    c.drawCentredString(0, -2, "L. Artola")
    c.restoreState()

    # Small gold line separator on spine
    c.setStrokeColor(ACCENT_COLOR)
    c.setLineWidth(0.5)
    c.line(spine_center_x, PAGE_HEIGHT / 2 - 5, spine_center_x, PAGE_HEIGHT / 2 + 5)


def wrap_text(text, font_name, font_size, max_width):
    """Simple word-wrap that returns list of lines."""
    from reportlab.pdfbase.pdfmetrics import stringWidth
    words = text.split()
    lines = []
    current_line = ""
    for word in words:
        test_line = f"{current_line} {word}".strip()
        if stringWidth(test_line, font_name, font_size) <= max_width:
            current_line = test_line
        else:
            if current_line:
                lines.append(current_line)
            current_line = word
    if current_line:
        lines.append(current_line)
    return lines


def draw_back_cover(c):
    """Back cover: blurb, features, author bio."""
    left_x = BACK_SAFE_X + 15
    text_w = BACK_SAFE_W - 30
    y = SAFE_TOP_Y - 60

    # ─── Back cover title ───
    c.setFillColor(ACCENT_COLOR)
    c.setFont("Playfair", 18)
    c.drawString(left_x, y, "¿Por qué este libro?")

    # Gold underline
    y -= 8
    c.setStrokeColor(ACCENT_COLOR)
    c.setLineWidth(1)
    c.line(left_x, y, left_x + 140, y)

    # ─── Main blurb ───
    y -= 28
    blurb = (
        "Tienes algo que contar. Tal vez es una guía técnica, un ensayo personal "
        "o ese proyecto que llevas años postergando. Pero entre tu idea y un libro "
        "publicado hay un abismo de configuraciones, formatos y herramientas que "
        "nadie te enseñó a cruzar."
    )
    c.setFillColor(TEXT_LIGHT)
    c.setFont("Lato", 10)
    for line in wrap_text(blurb, "Lato", 10, text_w):
        c.drawString(left_x, y, line)
        y -= 14

    y -= 10
    blurb2 = (
        "Este libro es el puente. En 100 páginas aprenderás a convertir texto plano "
        "en un libro profesional listo para Amazon KDP, sin depender de editores "
        "de texto pesados ni flujos de trabajo imposibles."
    )
    for line in wrap_text(blurb2, "Lato", 10, text_w):
        c.drawString(left_x, y, line)
        y -= 14

    # ─── What you'll learn ───
    y -= 20
    c.setFillColor(ACCENT_COLOR)
    c.setFont("Playfair", 13)
    c.drawString(left_x, y, "Lo que encontrarás dentro:")

    y -= 6
    c.setStrokeColor(ACCENT_COLOR)
    c.setLineWidth(0.5)
    c.line(left_x, y, left_x + 120, y)

    features = [
        "Escritura en AsciiDoc: potente y sin distracciones",
        "Builds automatizados con Docker",
        "Generación de PDF, EPUB y HTML desde un solo fuente",
        "Publicación directa en Amazon KDP",
        "Tipografías profesionales y temas personalizables",
        "Flujos de trabajo reproducibles y versionables",
    ]

    y -= 22
    c.setFont("Lato", 9)
    for feat in features:
        c.setFillColor(ACCENT_COLOR)
        c.drawString(left_x, y, "▸")
        c.setFillColor(TEXT_LIGHT)
        c.drawString(left_x + 12, y, feat)
        y -= 16

    # ─── Pull quote ───
    y -= 18
    c.setStrokeColor(ACCENT_COLOR)
    c.setLineWidth(2)
    c.line(left_x, y + 12, left_x, y - 30)

    c.setFillColor(TEXT_DIM)
    c.setFont("Lato-Italic", 10)
    quote = "\"Escribir un libro debería ser tan natural como escribir código. Este libro lo hace posible.\""
    for line in wrap_text(quote, "Lato-Italic", 10, text_w - 20):
        c.drawString(left_x + 12, y, line)
        y -= 14

    # ─── Bottom info ───
    y = SAFE_BOT_Y + 40
    c.setFillColor(TEXT_DIM)
    c.setFont("Lato", 8)
    c.drawString(left_x, y, "Categoría: Informática / Autopublicación")
    y -= 12
    c.drawString(left_x, y, "Idioma: Español")

    # Note: barcode zone is handled by KDP automatically
    # The yellow zone in the template (bottom-right of back cover) is reserved


def extract_front_cover_jpg(pdf_path, jpg_path, dpi=300):
    """Extract just the front cover from the KDP spread PDF and save as JPG.

    Crops the front panel (right side of the spread) at the trim boundary,
    excluding bleed, spine and back cover.
    """
    import fitz  # PyMuPDF

    doc = fitz.open(pdf_path)
    page = doc[0]

    # Crop rectangle: front cover trim area (no bleed)
    # In PDF coords (origin bottom-left), but PyMuPDF uses top-left origin,
    # so y is inverted: top=0, bottom=PAGE_HEIGHT
    clip = fitz.Rect(
        FRONT_TRIM_X,                   # left  (after spine)
        BLEED,                          # top   (skip top bleed)
        FRONT_TRIM_X + TRIM_W,          # right (trim edge)
        PAGE_HEIGHT - BLEED,            # bottom (skip bottom bleed)
    )

    # Render at high resolution
    zoom = dpi / 72
    mat = fitz.Matrix(zoom, zoom)
    pix = page.get_pixmap(matrix=mat, clip=clip)

    # Save as JPEG
    pix.save(jpg_path, output="jpeg", jpg_quality=95)
    doc.close()

    w_in = TRIM_W / 72
    h_in = (PAGE_HEIGHT - 2 * BLEED) / 72
    print(f"✅ Portada JPG: {jpg_path}")
    print(f"   Dimensiones: {pix.width} x {pix.height} px ({w_in:.1f} x {h_in:.1f} in @ {dpi} DPI)")


def generate_cover(output_path):
    """Generate the complete KDP cover PDF and front cover JPG."""
    register_fonts()

    c = canvas.Canvas(output_path, pagesize=(PAGE_WIDTH, PAGE_HEIGHT))
    c.setTitle("Tus 100 páginas - Portada KDP")
    c.setAuthor("Luis Artola")

    # Layer 1: Background
    draw_background(c)

    # Layer 2: Decorative elements
    draw_decorative_elements(c)

    # Layer 3: Spine
    draw_spine(c)

    # Layer 4: Front cover
    draw_front_cover(c)

    # Layer 5: Back cover
    draw_back_cover(c)

    c.save()
    print(f"✅ Portada generada: {output_path}")
    print(f"   Dimensiones: {PAGE_WIDTH} x {PAGE_HEIGHT} pts ({PAGE_WIDTH/72:.3f} x {PAGE_HEIGHT/72:.3f} in)")
    print(f"   Lomo: {SPINE_W:.1f} pts ({SPINE_W/72:.3f} in)")
    print(f"   Bleed: {BLEED:.0f} pts ({BLEED/72:.3f} in)")

    # Generate front cover JPG alongside the PDF
    jpg_path = output_path.replace(".pdf", "").replace("-kdp", "") + ".jpg"
    extract_front_cover_jpg(output_path, jpg_path)


if __name__ == "__main__":
    output = sys.argv[1] if len(sys.argv) > 1 else "cover-kdp.pdf"
    generate_cover(output)

