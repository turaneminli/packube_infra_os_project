#!/usr/bin/env bash

set -u

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${1:-$ROOT_DIR/results_extra}"
mkdir -p "$OUT_DIR"

BAD="$ROOT_DIR/rbac/rbac-bad.yaml"
OUT_TXT="$OUT_DIR/rbac_bad_binding_result.txt"

# ensure reruns
kubectl delete -f "$BAD" --ignore-not-found >/dev/null 2>&1 || true

echo "[*] Applying bad RoleBinding (cluster-admin) to tenant-a..."
msg="$(kubectl apply -f "$BAD" 2>&1 || true)"

echo "$msg" > "$OUT_TXT"

if echo "$msg" | grep -Eqi "denied|forbidden"; then
  echo "[+] DENIED as expected. See $OUT_TXT"
else
  echo "[!] NOT denied (allowed). See $OUT_TXT"
  # cleanup if it got created
  kubectl delete -f "$BAD" --ignore-not-found >/dev/null 2>&1 || true
fi
