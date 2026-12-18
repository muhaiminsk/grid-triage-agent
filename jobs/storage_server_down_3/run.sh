#!/bin/bash
PORT=7513
URL=http://127.0.0.1:$PORT/cms-store/store/user/analysis/lumi_mask_2026.json
SRV=  # no storage server is listening on this port
trap 'kill $SRV 2>/dev/null' EXIT
echo "reading s3://cms-store/store/user/analysis/lumi_mask_2026.json from the object store at 127.0.0.1:$PORT"
code=$(curl -sS --max-time 15 -o lumi_mask_2026.json -w "%{http_code}" "$URL"); rc=$?
if [ $rc -ne 0 ] || [ "$code" != "200" ]; then
  echo "ERROR: GET s3://cms-store/store/user/analysis/lumi_mask_2026.json failed (curl exit $rc, HTTP $code)" >&2
  [ -s lumi_mask_2026.json ] && cat lumi_mask_2026.json >&2 && echo >&2
  exit 6
fi
echo "read complete"

