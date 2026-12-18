#!/bin/bash
PORT=7512
URL=http://127.0.0.1:$PORT/cms-store/store/mc/dy/nano_0007.root
SRV=  # no storage server is listening on this port
trap 'kill $SRV 2>/dev/null' EXIT
echo "reading s3://cms-store/store/mc/dy/nano_0007.root from the object store at 127.0.0.1:$PORT"
code=$(curl -sS --max-time 15 -o nano_0007.root -w "%{http_code}" "$URL"); rc=$?
if [ $rc -ne 0 ] || [ "$code" != "200" ]; then
  echo "ERROR: GET s3://cms-store/store/mc/dy/nano_0007.root failed (curl exit $rc, HTTP $code)" >&2
  [ -s nano_0007.root ] && cat nano_0007.root >&2 && echo >&2
  exit 6
fi
echo "read complete"

