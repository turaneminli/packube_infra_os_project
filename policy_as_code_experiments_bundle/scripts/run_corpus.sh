#!/usr/bin/env bash

set -u

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CORPUS_DIR="$ROOT_DIR/corpus"

OUT_DIR="${1:-$ROOT_DIR/results_extra}"
OUT_CSV="$OUT_DIR/policy_corpus_results.csv"

mkdir -p "$OUT_DIR"
echo "case,resource,namespace,result,message_snippet" > "$OUT_CSV"

echo "[*] Running policy corpus from: $CORPUS_DIR"
for f in "$CORPUS_DIR"/*.yaml; do
  case_name="$(basename "$f")"
  kind="$(grep -m1 '^kind:' "$f" | awk '{print $2}')"
  ns="$(grep -m1 '^  namespace:' "$f" | awk '{print $2}')"
  name="$(grep -m1 '^  name:' "$f" | awk '{print $2}')"

  # ensure reruns work: delete best-effort first
  kubectl delete -f "$f" --ignore-not-found >/dev/null 2>&1 || true

  msg="$(kubectl apply -f "$f" 2>&1 || true)"

  if echo "$msg" | grep -Eqi "denied|forbidden"; then
    result="DENIED"
    snippet="$(echo "$msg" | tr '\n' ' ' | cut -c1-160)"
  else
    result="ALLOWED"
    snippet="$(echo "$msg" | tr '\n' ' ' | cut -c1-160)"
    # cleanup allowed resources to keep cluster clean
    kubectl delete -f "$f" --ignore-not-found >/dev/null 2>&1 || true
  fi

  echo "${case_name},${kind}/${name},${ns},${result},"${snippet}"" >> "$OUT_CSV"
done

echo "[+] Wrote $OUT_CSV"
