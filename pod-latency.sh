#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 2 ]; then
  echo "Usage: $0 <namespace> <output_csv>"
  exit 1
fi

NS="$1"
OUT="$2"
ITER=20

echo "run_id,latency_seconds" > "$OUT"

for i in $(seq 1 $ITER); do
  name="latency-test-$i"
  t0=$(date +%s)
  kubectl run "$name" -n "$NS" \
    --image=busybox:1.36 \
    --restart=Never \
    --command -- sh -c "sleep 5" >/dev/null 2>&1

  if ! kubectl wait --for=condition=Ready pod/"$name" -n "$NS" --timeout=90s >/dev/null 2>&1; then
    echo "Pod $name did not become Ready" >&2
    kubectl delete pod "$name" -n "$NS" --ignore-not-found >/dev/null 2>&1
    continue
  fi

  t1=$(date +%s)
  latency=$((t1 - t0))
  echo "$i,$latency" >> "$OUT"

  kubectl delete pod "$name" -n "$NS" --ignore-not-found >/dev/null 2>&1
done

echo "Wrote $OUT"
