#!/usr/bin/env bash

OUT="connectivity_baseline.csv"
echo "src_ns,dst_ns,success_count,total,success_ratio" > "$OUT"

namespaces=("tenant-a" "tenant-b" "tenant-c" "tenant-d")

for src in "${namespaces[@]}"; do
  for dst in "${namespaces[@]}"; do
    success=0
    total=10

    for i in $(seq 1 $total); do
      kubectl exec -n "$src" ${src}-test -- \
        curl -s --max-time 3 http://${dst}-svc.${dst}.svc.cluster.local >/dev/null 2>&1
      if [ $? -eq 0 ]; then
        success=$((success+1))
      fi
    done

    ratio=$(awk -v s="$success" -v t="$total" 'BEGIN { if (t==0) print "0.00"; else printf "%.2f", s/t }')
    echo "$src,$dst,$success,$total,$ratio" >> "$OUT"
  done
done

echo "Wrote $OUT"

