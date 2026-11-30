import os
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

SCRIPT_PATH = Path(os.path.dirname(os.path.abspath(__file__)))


class PrefixedHandler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=SCRIPT_PATH / "docs", **kwargs)

    def translate_path(self, path):
        prefix = "/syn-cards"
        if path == prefix:
            path = prefix + "/"

        if not path.startswith(prefix + "/"):
            return "/__not_found__"

        return super().translate_path(path[len(prefix):])


print("Webserver started at http://localhost:8000/syn-cards")
ThreadingHTTPServer(("127.0.0.1", 8000), PrefixedHandler).serve_forever()
