#!/bin/bash
PORT=7501
URL=http://127.0.0.1:$PORT/cms-store/store/group/higgs/histograms.root
python3 storage_mock.py --mode denied --port $PORT &
SRV=$!
sleep 2
trap 'kill $SRV 2>/dev/null' EXIT
echo "processing 5000 events"
head -c 2000000 /dev/urandom > histograms.root
echo "writing histograms.root to s3://cms-store/store/group/higgs/histograms.root"
code=$(curl -sS --max-time 15 -X PUT --data-binary @histograms.root -o put_response.xml -w "%{http_code}" "$URL"); rc=$?
if [ $rc -ne 0 ] || [ "$code" != "200" ]; then
  echo "ERROR: PUT s3://cms-store/store/group/higgs/histograms.root failed (curl exit $rc, HTTP $code)" >&2
  [ -s put_response.xml ] && cat put_response.xml >&2 && echo >&2
  exit 8
fi
echo "upload complete"

