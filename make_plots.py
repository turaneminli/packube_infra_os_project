import os
import pandas as pd
import matplotlib.pyplot as plt

# ---------- Connectivity heatmaps ----------


def connectivity_heatmap(csv_path, title, out_png):
    import pandas as pd
    import matplotlib.pyplot as plt

    df = pd.read_csv(csv_path)
    df["ratio"] = df["success_count"] / df["total"]
    pivot = df.pivot(index="src_ns", columns="dst_ns", values="ratio")

    plt.figure()
    plt.imshow(pivot.values, aspect="auto", vmin=0.0, vmax=1.0)  # FIXED SCALE
    plt.xticks(range(len(pivot.columns)),
               pivot.columns, rotation=45, ha="right")
    plt.yticks(range(len(pivot.index)), pivot.index)
    plt.colorbar(label="Success ratio")
    plt.title(title)
    plt.tight_layout()
    plt.savefig(out_png, dpi=200)
    plt.close()


connectivity_heatmap("results/connectivity_baseline.csv",
                     "Connectivity Matrix (Baseline)", "results/fig_connectivity_baseline.png")
connectivity_heatmap("results/connectivity_secured.csv",
                     "Connectivity Matrix (Secured)", "results/fig_connectivity_secured.png")

# ---------- Pod latency boxplot ----------


def latency_boxplot(paths, labels, title, out_png):
    series = []
    for p in paths:
        df = pd.read_csv(p)
        series.append(df["latency_seconds"])
    plt.figure()
    plt.boxplot(series, labels=labels)
    plt.ylabel("Pod Ready latency (s)")
    plt.title(title)
    plt.tight_layout()
    plt.savefig(out_png, dpi=200)
    plt.close()


lat_paths = []
lat_labels = []
if os.path.exists("results/pod_latency_baseline.csv"):
    lat_paths.append("results/pod_latency_baseline.csv")
    lat_labels.append("Baseline")
if os.path.exists("results/pod_latency_secured.csv"):
    lat_paths.append("results/pod_latency_secured.csv")
    lat_labels.append("Secured")

if lat_paths:
    latency_boxplot(lat_paths, lat_labels,
                    "Pod Creation Latency (Baseline vs Secured)",
                    "results/fig_pod_latency.png")

print("Plots written to results/")
