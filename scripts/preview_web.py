"""Serve the exact GitHub Pages project paths on loopback."""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import argparse

parser = argparse.ArgumentParser()
parser.add_argument('--port', type=int, default=4173)
args = parser.parse_args()
root = Path(__file__).resolve().parents[1] / 'dist'
if not (root / 'app/index.html').exists():
    raise SystemExit('Run scripts/build_web.sh first.')

class Handler(SimpleHTTPRequestHandler):
    def do_GET(self):
        if self.path == '/':
            self.send_response(302)
            self.send_header('Location', '/packping/')
            self.end_headers()
            return
        if self.path == '/packping':
            self.send_response(301)
            self.send_header('Location', '/packping/')
            self.end_headers()
            return
        if not self.path.startswith('/packping/'):
            self.send_error(404)
            return
        self.path = self.path.removeprefix('/packping')
        super().do_GET()

print(f'Preview: http://127.0.0.1:{args.port}/packping/', flush=True)
ThreadingHTTPServer(('127.0.0.1', args.port), partial(Handler, directory=str(root))).serve_forever()
