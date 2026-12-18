#!/bin/bash
PORT=7493
URL=http://127.0.0.1:$PORT/cms-store/store/calib/ecal_laser_2026.db
python3 storage_mock.py --mode notfound --port $PORT &
SRV=$!
sleep 2
trap 'kill $SRV 2>/dev/null' EXIT
echo "reading s3://cms-store/store/calib/ecal_laser_2026.db from the object store at 127.0.0.1:$PORT"
code=$(curl -sS --max-time 15 -o ecal_laser_2026.db -w "%{http_code}" "$URL"); rc=$?
if [ $rc -ne 0 ] || [ "$code" != "200" ]; then
  echo "ERROR: GET s3://cms-store/store/calib/ecal_laser_2026.db failed (curl exit $rc, HTTP $code)" >&2
  [ -s ecal_laser_2026.db ] && cat ecal_laser_2026.db >&2 && echo >&2
  exit 7
fi
echo "read complete"

