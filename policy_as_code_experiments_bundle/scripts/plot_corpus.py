import pandas as pd
import matplotlib.pyplot as plt
from pathlib import Path
import sys

out_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("results_extra")
csv_path = out_dir / "policy_corpus_results.csv"

df = pd.read_csv(csv_path)
counts = df["result"].value_counts()

plt.figure()
plt.bar(counts.index, counts.values)
plt.ylabel("Count")
plt.title("Policy Corpus Results (Gatekeeper Admission Decisions)")
plt.tight_layout()
plt.savefig(out_dir / "fig_policy_corpus_bar.png", dpi=200)

# Also write a small summary table
summary = df.groupby("result").size().reset_index(name="count")
summary.to_csv(out_dir / "table_policy_corpus_summary.csv", index=False)
print("Wrote:", out_dir / "fig_policy_corpus_bar.png")
print("Wrote:", out_dir / "table_policy_corpus_summary.csv")
