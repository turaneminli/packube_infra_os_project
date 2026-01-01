import pandas as pd


def summarize_connectivity(path):
    df = pd.read_csv(path)
    df["ratio"] = df["success_count"] / df["total"]
    # off-diagonal = cross-tenant
    df["is_cross"] = df["src_ns"] != df["dst_ns"]
    cross = df[df["is_cross"]]["ratio"].mean()
    self_ = df[~df["is_cross"]]["ratio"].mean()
    return self_, cross


b_self, b_cross = summarize_connectivity("results/connectivity_baseline.csv")
s_self, s_cross = summarize_connectivity("results/connectivity_secured.csv")

summary = pd.DataFrame([
    {"config": "Baseline", "self_mean_ratio": round(
        b_self, 3), "cross_mean_ratio": round(b_cross, 3)},
    {"config": "Secured",  "self_mean_ratio": round(
        s_self, 3), "cross_mean_ratio": round(s_cross, 3)},
])

summary.to_csv("results/table_connectivity_summary.csv", index=False)
print(summary)
print("Wrote results/table_connectivity_summary.csv")
