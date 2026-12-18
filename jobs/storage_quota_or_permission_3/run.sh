#!/bin/bash
PORT=7503
URL=http://127.0.0.1:$PORT/cms-store/store/group/top/fit_results.root
python3 storage_mock.py --mode denied --port $PORT &
SRV=$!
sleep 2
trap 'kill $SRV 2>/dev/null' EXIT
echo "processing 5000 events"
head -c 2000000 /dev/urandom > fit_results.root
echo "writing fit_results.root to s3://cms-store/store/group/top/fit_results.root"
code=$(curl -sS --max-time 15 -X PUT --data-binary @fit_results.root -o put_response.xml -w "%{http_code}" "$URL"); rc=$?
if [ $rc -ne 0 ] || [ "$code" != "200" ]; then
  echo "ERROR: PUT s3://cms-store/store/group/top/fit_results.root failed (curl exit $rc, HTTP $code)" >&2
  [ -s put_response.xml ] && cat put_response.xml >&2 && echo >&2
  exit 8
fi
echo "upload complete"

