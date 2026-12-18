#!/bin/bash
PORT=7492
URL=http://127.0.0.1:$PORT/cms-store/store/mc/wjets/nano_0113.root
python3 storage_mock.py --mode notfound --port $PORT &
SRV=$!
sleep 2
trap 'kill $SRV 2>/dev/null' EXIT
echo "reading s3://cms-store/store/mc/wjets/nano_0113.root from the object store at 127.0.0.1:$PORT"
code=$(curl -sS --max-time 15 -o nano_0113.root -w "%{http_code}" "$URL"); rc=$?
if [ $rc -ne 0 ] || [ "$code" != "200" ]; then
  echo "ERROR: GET s3://cms-store/store/mc/wjets/nano_0113.root failed (curl exit $rc, HTTP $code)" >&2
  [ -s nano_0113.root ] && cat nano_0113.root >&2 && echo >&2
  exit 7
fi
echo "read complete"

