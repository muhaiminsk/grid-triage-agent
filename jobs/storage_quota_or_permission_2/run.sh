#!/bin/bash
PORT=7502
URL=http://127.0.0.1:$PORT/cms-store/store/user/samit/skim_output.root
python3 storage_mock.py --mode quota --port $PORT &
SRV=$!
sleep 2
trap 'kill $SRV 2>/dev/null' EXIT
echo "processing 5000 events"
head -c 2000000 /dev/urandom > skim_output.root
echo "writing skim_output.root to s3://cms-store/store/user/samit/skim_output.root"
code=$(curl -sS --max-time 15 -X PUT --data-binary @skim_output.root -o put_response.xml -w "%{http_code}" "$URL"); rc=$?
if [ $rc -ne 0 ] || [ "$code" != "200" ]; then
  echo "ERROR: PUT s3://cms-store/store/user/samit/skim_output.root failed (curl exit $rc, HTTP $code)" >&2
  [ -s put_response.xml ] && cat put_response.xml >&2 && echo >&2
  exit 8
fi
echo "upload complete"

