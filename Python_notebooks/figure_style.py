"""Shared figure style for all article figures.

Import in every plotting script:
    from figure_style import apply_style, finish_layout, MASKS, MASK_STYLE, ...
Change a colour, font or spacing here once, and every figure follows.

Masking colours reflect how much the input is restricted to forest:
    full scene (tan: forest plus open land) -> forest masked (green) -> inward-buffered (dark green)
    The three colours also differ clearly in lightness, so they stay distinguishable in greyscale.
"""

import matplotlib.pyplot as plt
from matplotlib import font_manager

# Labels used in every figure (keep identical to the text)
MASKS = {"all_pixels": "Full scene",
         "forest_only": "Forest mask",
         "buffered_forest": "Buffered mask"}
SITES = {"otepaa": "Otepää", "soomaa": "Soomaa"}
WINDOWS = {"w3": "3 × 3 pixel window", "w9": "9 × 9 pixel window"}
WINDOW_ROW_LABELS = {"w3": "3 × 3 pixel window", "w9": "9 × 9 pixel window"}
K_VALUES = [20, 40, 60, 100, 200, 500, 1000]
K_LABELLED = [20, 60, 200, 1000]   # tick marks for every k, numbers only for these (avoids overlap)


def k_tick_labels():
    return [str(k) if k in K_LABELLED else "" for k in K_VALUES]

# Colour, line style and marker per masking strategy
MASK_STYLE = {
    "all_pixels":      {"color": "#C9962B", "linestyle": "-",  "marker": "o"},
    "forest_only":     {"color": "#3F8F52", "linestyle": "--", "marker": "s"},
    "buffered_forest": {"color": "#1F5633", "linestyle": ":",  "marker": "^"},
}

# Figure width = text width of the Word manuscript (A4, 2.54 cm margins = 15.9 cm = 6.3 in),
# so figures are inserted at 100% and the font sizes below are the sizes readers see.
FULL_WIDTH = 6.3

# One size for all text (headings, labels, legend, panel letters); ticks slightly smaller
TEXT_SIZE = 9
TICK_SIZE = 8.5

# Spacing, in inches, used for every gap between figure elements
GAP = 0.08          # between labels, headings and panels
PANEL_PAD = 0.6     # space between panels (tight_layout units, relative to font size)


def _font():
    """Arial if installed, otherwise a close substitute (reported once)."""
    for name in ["Arial", "Liberation Sans", "DejaVu Sans"]:
        try:
            font_manager.findfont(font_manager.FontProperties(family=name), fallback_to_default=False)
            if name != "Arial":
                print(f"Arial not found; using {name}.")
            return name
        except ValueError:
            continue
    return "sans-serif"


def apply_style():
    plt.rcParams.update({
        "font.family": _font(),
        "font.size": TEXT_SIZE,
        "axes.labelsize": TEXT_SIZE,
        "axes.titlesize": TEXT_SIZE,
        "axes.titlelocation": "center",
        "axes.titlepad": GAP * 72,          # inches -> points
        "axes.labelpad": GAP * 72 * 0.6,
        "xtick.labelsize": TICK_SIZE,
        "ytick.labelsize": TICK_SIZE,
        "legend.fontsize": TEXT_SIZE,
        "lines.linewidth": 1.4,
        "lines.markersize": 4.5,
        "axes.spines.top": False,
        "axes.spines.right": False,
        "pdf.fonttype": 42,
        "savefig.dpi": 600,
        "savefig.bbox": "tight",
        "savefig.pad_inches": 0.05,
    })


def _fig_bbox(artist, fig, renderer):
    return artist.get_window_extent(renderer).transformed(fig.transFigure.inverted())


def finish_layout(fig, axes, legend_handles, ylabel, xlabel, site_names=None, rows_per_site=2,
                  legend_columns=3):
    """Arrange panels, then place site names, axis labels and legend with equal gaps.
    Positions are measured from the drawn text, so the gaps are the same in every figure."""
    fig.tight_layout(rect=[0.12, 0.1, 1, 1], h_pad=PANEL_PAD, w_pad=PANEL_PAD)
    fig.canvas.draw()
    r = fig.canvas.get_renderer()
    gx = GAP / fig.get_figwidth()      # gap in figure units, horizontal
    gy = GAP / fig.get_figheight()     # gap in figure units, vertical
    n_rows, n_cols = axes.shape

    # Left edge of the row labels and tick labels of the first column
    left_edge = min(min(_fig_bbox(axes[i, 0].yaxis.label, fig, r).x0 for i in range(n_rows)),
                    min(_fig_bbox(t, fig, r).x0 for i in range(n_rows)
                        for t in axes[i, 0].get_yticklabels() if t.get_text()))
    x = left_edge - gx

    # Site names: plain text, centred on their rows
    if site_names:
        texts = []
        for s, name in enumerate(site_names):
            top = axes[s * rows_per_site, 0].get_position()
            bottom = axes[s * rows_per_site + rows_per_site - 1, 0].get_position()
            texts.append(fig.text(x, (top.y1 + bottom.y0) / 2, name, rotation=90,
                                  ha="right", va="center", fontsize=TEXT_SIZE))
        fig.canvas.draw()
        x = min(_fig_bbox(t, fig, r).x0 for t in texts) - gx

    # Overall y-axis label, centred on all panels
    top, bottom = axes[0, 0].get_position(), axes[-1, 0].get_position()
    fig.text(x, (top.y1 + bottom.y0) / 2, ylabel, rotation=90, ha="right", va="center",
             fontsize=TEXT_SIZE)

    # Overall x-axis label, centred under all columns
    x_left, x_right = axes[-1, 0].get_position().x0, axes[-1, -1].get_position().x1
    tick_bottom = min(_fig_bbox(t, fig, r).y0 for c in range(n_cols)
                      for t in axes[-1, c].get_xticklabels() if t.get_text())
    xl = fig.text((x_left + x_right) / 2, tick_bottom - gy, xlabel, ha="center", va="top",
                  fontsize=TEXT_SIZE)
    fig.canvas.draw()

    # Legend below the x-axis label
    fig.legend(handles=legend_handles, loc="upper center", ncol=legend_columns, frameon=False,
               bbox_to_anchor=((x_left + x_right) / 2, _fig_bbox(xl, fig, r).y0 - gy),
               fontsize=TEXT_SIZE, handlelength=2.4, columnspacing=1.5, borderaxespad=0)
