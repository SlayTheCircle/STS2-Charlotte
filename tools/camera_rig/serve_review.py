"""Serve the animation review and its public-facing media on localhost."""
import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit

from review_page import LABELS, REFERENCES

DEFAULT_REVIEW = Path(__file__).resolve().parents[2] / "local_dev/camera-review/full"
MEDIA = {f"/clips/{key}.webp" for key in LABELS} | {f"/references/{name}.webp" for name in REFERENCES.values()} | {
    f"/screens-{branch}/{media}"
    for branch in ("stable", "beta") for media in ("battle.png", "merchant.png", "rest_site.png", "gameplay.webp")
}


MEDIA.update(("/clips/die_steps.webp", "/clips/revive_steps.webp", "/screens-beta/recovery.webp"))
MEDIA.update(f"/packages/STS2-Charlotte-animation-rc-game-{version}.zip" for version in ("0.111.1", "0.114.0"))


class ReviewHandler(SimpleHTTPRequestHandler):
    def send_head(self):
        path = urlsplit(self.path).path
        if path in ("/", "/Charlotte.html"):
            self.path = "/Charlotte.html"
        elif path not in MEDIA:
            self.send_error(404)
            return None
        return super().send_head()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, default=8765)
    parser.add_argument("--directory", type=Path, default=DEFAULT_REVIEW)
    args = parser.parse_args()
    if not (args.directory / "Charlotte.html").is_file():
        parser.error("Missing Charlotte.html")
    handler = partial(ReviewHandler, directory=str(args.directory))
    with ThreadingHTTPServer(("127.0.0.1", args.port), handler) as server:
        print(f"http://127.0.0.1:{server.server_port}/", flush=True)
        server.serve_forever()
