"""Reproduces the before/after data quality chart from the README."""
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

BG = "#090e12"
CARD = "#11171c"
TEXT = "#f3f5f8"
MUTED = "#8f9aa4"
CYAN = "#00e0e0"
GRAY = "#2a3138"

plt.rcParams.update({
    "figure.facecolor": BG, "axes.facecolor": CARD, "savefig.facecolor": BG,
    "text.color": TEXT, "axes.labelcolor": MUTED, "xtick.color": MUTED,
    "ytick.color": MUTED, "axes.edgecolor": "#242a30", "font.size": 11,
})

sources = ["CRM System", "Policy DB", "Claims Feed", "Billing API", "Legacy DW"]
before = [88, 91, 84, 93, 79]
after = [99, 99.5, 98.8, 99.2, 98.4]

x = np.arange(len(sources))
width = 0.35

fig, ax = plt.subplots(figsize=(8, 4.5))
ax.bar(x - width / 2, before, width, label="Before validation", color=GRAY)
ax.bar(x + width / 2, after, width, label="After automated checks", color=CYAN)
ax.set_xticks(x)
ax.set_xticklabels(sources)
ax.set_ylabel("Data quality score (%)")
ax.set_ylim(70, 100)
ax.set_title("Data quality score by source system — before & after", color=TEXT)
ax.legend(facecolor=CARD, edgecolor="#242a30", labelcolor=TEXT)
for spine in ("top", "right"):
    ax.spines[spine].set_visible(False)
fig.tight_layout()
fig.savefig("assets/data_quality_before_after.png", dpi=150)
print("Chart written to assets/data_quality_before_after.png")
