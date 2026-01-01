#!/usr/bin/env bash

OUT="connectivity_secured.csv"
echo "src_ns,dst_ns,success_count,total" > "$OUT"

namespaces="tenant-a tenant-b tenant-c tenant-d"

echo "Starting secured connectivity scan..." >&2

for src in $namespaces; do
  echo " Source: $src" >&2
  for dst in $namespaces; do
    echo "   -> Dest: $dst" >&2
    success=0
    total=10
    i=1

    while [ $i -le $total ]; do
      kubectl exec -n "$src" "${src}-test" -- \
        curl -s --max-time 3 "http://${dst}-svc.${dst}.svc.cluster.local" >/dev/null 2>&1

      if [ $? -eq 0 ]; then
        success=$((success+1))
      fi

      i=$((i+1))
    done

    echo "   $src,$dst,$success,$total" >&2
    echo "$src,$dst,$success,$total" >> "$OUT"
  done
done

echo "Finished. Wrote $OUT" >&2
