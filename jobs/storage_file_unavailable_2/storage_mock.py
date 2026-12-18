"""A tiny S3-style object store endpoint (in the style of Ceph RadosGW) that misbehaves on purpose.

The storage scenarios start it inside the job, on the worker, so that the job's real HTTP requests fail in a real way:
  slow      accepts the connection but never answers (the client times out)
  notfound  answers GET with 404 NoSuchKey (the object is not in the bucket)
  denied    answers PUT with 403 AccessDenied (no write permission on the bucket)
  quota     answers PUT with 403 QuotaExceeded (the bucket or user is over quota)
For the "server down" scenarios nothing is started, so the connection is refused.
It exits on its own after --lifetime seconds."""
import argparse
import http.server
import threading
import time
import uuid

ap = argparse.ArgumentParser()
ap.add_argument("--mode", choices=["slow", "notfound", "denied", "quota"], required=True)
ap.add_argument("--port", type=int, default=7480)
ap.add_argument("--lifetime", type=int, default=300)
MODE = None


class Handler(http.server.BaseHTTPRequestHandler):
    server_version = "Ceph Object Gateway (mock)"

    def log_message(self, *args):
        pass

    def _error(self, status, code, message):
        body = ('<?xml version="1.0" encoding="UTF-8"?><Error>'
                f"<Code>{code}</Code><Message>{message}</Message><Resource>{self.path}</Resource>"
                f"<RequestId>tx{uuid.uuid4().hex[:24]}</RequestId></Error>").encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/xml")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if MODE == "slow":
            time.sleep(3600)
        elif MODE == "notfound":
            self._error(404, "NoSuchKey", "The specified key does not exist.")
        else:
            self._error(405, "MethodNotAllowed", "The specified method is not allowed against this resource.")

    def do_PUT(self):
        n = int(self.headers.get("Content-Length") or 0)
        if n:
            self.rfile.read(n)
        if MODE == "slow":
            time.sleep(3600)
        elif MODE == "denied":
            self._error(403, "AccessDenied", "Access Denied")
        elif MODE == "quota":
            self._error(403, "QuotaExceeded", "The bucket quota has been exceeded.")
        else:
            self._error(405, "MethodNotAllowed", "The specified method is not allowed against this resource.")


if __name__ == "__main__":
    a = ap.parse_args()
    MODE = a.mode
    srv = http.server.ThreadingHTTPServer(("127.0.0.1", a.port), Handler)
    srv.daemon_threads = True
    threading.Timer(a.lifetime, srv.shutdown).start()
    srv.serve_forever()
