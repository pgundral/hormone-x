import pandas as pd
import seaborn as sns
import matplotlib.pyplot as plt

# Your summary data
data = [
    # Glucose values
    {"cohort": "T2DM", "mean": 98.3, "std": 22.5, "biomarker": "Glucose"},
    {"cohort": "Hypothyroid", "mean": 81.4, "std": 10.6, "biomarker": "Glucose"},
    {"cohort": "Both", "mean": 98.0, "std": 17.3, "biomarker": "Glucose"},
    # Free T4 values
    {"cohort": "T2DM", "mean": None, "std": None, "biomarker": "Free T4"},
    {"cohort": "Hypothyroid", "mean": 0.255, "std": 0.093, "biomarker": "Free T4"},
    {"cohort": "Both", "mean": 0.238, "std": 0.084, "biomarker": "Free T4"},
]

df = pd.DataFrame(data)

# === Plot for Glucose ===
plt.figure(figsize=(6, 4))
sns.barplot(data=df[df.biomarker == "Glucose"], x="cohort", y="mean", edgecolor="black")
plt.axhline(85, ls="--", color="red", label="Normal Glucose = 85")
plt.title("Mean Glucose by Cohort")
plt.ylabel("mg/dL")
plt.legend()
plt.tight_layout()
plt.savefig("glucose_plot.png")
plt.clf()

# === Plot for Free T4 ===
plt.figure(figsize=(6, 4))
sns.barplot(data=df[df.biomarker == "Free T4"], x="cohort", y="mean", edgecolor="black")
plt.axhline(1.3, ls="--", color="red", label="Normal Free T4 = 1.3")
plt.title("Mean Free T4 by Cohort")
plt.ylabel("ng/dL")
plt.legend()
plt.tight_layout()
plt.savefig("freet4_plot.png")
