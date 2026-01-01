#!/usr/bin/env bash

set -u

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TS="$(date +%Y%m%d_%H%M%S)"
OUT_DIR="$ROOT_DIR/results_extra_${TS}"

mkdir -p "$OUT_DIR"

echo "============================================================"
echo "[*] Policy-as-Code Extras Runner"
echo "    Output: $OUT_DIR"
echo "============================================================"

echo "[*] Capturing environment..."
kubectl config current-context > "$OUT_DIR/context.txt" 2>/dev/null || true
kubectl version --short > "$OUT_DIR/kubectl_version.txt" 2>/dev/null || true
kubectl get nodes -o wide > "$OUT_DIR/nodes.txt" 2>/dev/null || true

echo "[*] Ensuring Gatekeeper is installed (non-destructive)..."
if ! kubectl get ns gatekeeper-system >/dev/null 2>&1; then
  echo "    - gatekeeper-system not found; installing Gatekeeper..."
  kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/release-3.14/deploy/gatekeeper.yaml
fi

echo "[*] Waiting for Gatekeeper pods (best-effort)..."
kubectl get pods -n gatekeeper-system > "$OUT_DIR/gatekeeper_pods_initial.txt" 2>/dev/null || true
# best-effort wait (doesn't fail hard)
kubectl wait --for=condition=Ready pod -l control-plane=controller-manager -n gatekeeper-system --timeout=180s >/dev/null 2>&1 || true
kubectl get pods -n gatekeeper-system -o wide > "$OUT_DIR/gatekeeper_pods_ready.txt" 2>/dev/null || true

echo "[*] Applying Gatekeeper templates/constraints (idempotent)..."
kubectl apply -f "$ROOT_DIR/gatekeeper/template-deny-hostnetwork.yaml" >/dev/null 2>&1 || true
kubectl apply -f "$ROOT_DIR/gatekeeper/constraint-deny-hostnetwork.yaml" >/dev/null 2>&1 || true
kubectl apply -f "$ROOT_DIR/gatekeeper/template-deny-hostpath.yaml" >/dev/null 2>&1 || true
kubectl apply -f "$ROOT_DIR/gatekeeper/constraint-deny-hostpath.yaml" >/dev/null 2>&1 || true
kubectl apply -f "$ROOT_DIR/gatekeeper/template-deny-clusteradmin-binding.yaml" >/dev/null 2>&1 || true
kubectl apply -f "$ROOT_DIR/gatekeeper/constraint-deny-clusteradmin-binding.yaml" >/dev/null 2>&1 || true

kubectl get constraints > "$OUT_DIR/constraints.txt" 2>/dev/null || true

echo "[*] Running policy corpus admission evaluation..."
bash "$ROOT_DIR/scripts/run_corpus.sh" "$OUT_DIR"

echo "[*] Running RBAC misconfiguration test..."
bash "$ROOT_DIR/scripts/run_rbac_test.sh" "$OUT_DIR"

echo "[*] Plotting (optional)..."
if command -v python >/dev/null 2>&1; then
  python "$ROOT_DIR/scripts/plot_corpus.py" "$OUT_DIR" >/dev/null 2>&1 || true
elif command -v python3 >/dev/null 2>&1; then
  python3 "$ROOT_DIR/scripts/plot_corpus.py" "$OUT_DIR" >/dev/null 2>&1 || true
else
  echo "    - python not found; skipping plots"
fi

echo "[+] Done."
echo "    Results folder: $OUT_DIR"
echo "    Key outputs:"
echo "      - policy_corpus_results.csv"
echo "      - table_policy_corpus_summary.csv (if python available)"
echo "      - fig_policy_corpus_bar.png (if python available)"
echo "      - rbac_bad_binding_result.txt"
echo "============================================================"
