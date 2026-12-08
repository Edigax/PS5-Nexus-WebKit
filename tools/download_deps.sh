#!/usr/bin/env bash
# Fetch elfldr and PS5-Nexus-Loader release assets into build/deps/.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEPS_DIR="$ROOT/build/deps"
mkdir -p "$DEPS_DIR"

ELFLDR_REPO="itsPLK/ps5-elfldr"
ELFLDR_DEST="$DEPS_DIR/elfldr.elf"
ELFLDR_SUBMODULE="$ROOT/third_party/ps5-elfldr"

LOADER_REPO="Edigax/PS5-Nexus-Loader"
AUTOLOAD_DEST="$DEPS_DIR/autoload.elf"

download_release() {
    local repo="$1" tag="$2" dest="$3"
    python3 - "$repo" "$tag" "$dest" <<'PY'
import hashlib, json, os, sys, time, urllib.request, gzip

repo, tag, dest = sys.argv[1], sys.argv[2], sys.argv[3]
sidecar = dest + ".sha256"

def sha256_of(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()

if os.path.isfile(dest) and os.path.isfile(sidecar):
    try:
        st_tag, st_hash = open(sidecar).read().split()
    except ValueError:
        st_tag, st_hash = "", ""
    if (tag == "latest" or st_tag == tag) and sha256_of(dest) == st_hash:
        print(f"{os.path.basename(dest)} already present and verified ({st_tag}).")
        sys.exit(0)

def fetch(url, attempts=5):
    last = None
    headers = {
        "User-Agent": "ps5-nexus-webkit-build",
        "Accept-Encoding": "gzip",
    }
    token = os.environ.get("GITHUB_TOKEN") or os.environ.get("GH_TOKEN")
    if token:
        headers["Authorization"] = f"Bearer {token}"
    for i in range(attempts):
        req = urllib.request.Request(url, headers=headers)
        try:
            with urllib.request.urlopen(req, timeout=60) as resp:
                data = resp.read()
                if resp.headers.get("Content-Encoding", "").lower() == "gzip":
                    data = gzip.decompress(data)
                return data
        except Exception as exc:
            last = exc
            time.sleep(1 + i)
    raise last

api_url = (
    f"https://api.github.com/repos/{repo}/releases/latest"
    if tag == "latest"
    else f"https://api.github.com/repos/{repo}/releases/tags/{tag}"
)

try:
    release = json.loads(fetch(api_url))
except Exception as exc:
    if os.path.isfile(dest):
        print(f"Warning: offline or rate-limited ({exc}); keeping cached {os.path.basename(dest)}.")
        sys.exit(0)
    print(f"Error: could not fetch release {tag} for {repo} ({exc}).", file=sys.stderr)
    sys.exit(1)

resolved_tag = release.get("tag_name") or tag
ext = os.path.splitext(dest)[1]
asset = next((a for a in release.get("assets", []) if a.get("name", "").endswith(ext)), None)
if asset is None:
    print(f"Error: {repo} release {resolved_tag} has no {ext} asset.", file=sys.stderr)
    sys.exit(1)

digest = asset.get("digest", "")
digest = digest.split(":", 1)[-1] if ":" in digest else digest

if os.path.isfile(dest) and digest and sha256_of(dest) == digest:
    with open(sidecar, "w") as f:
        f.write(f"{resolved_tag} {digest}\n")
    print(f"{os.path.basename(dest)} already present and verified ({resolved_tag}).")
    sys.exit(0)

url = asset["browser_download_url"]
print(f"Downloading {repo}@{resolved_tag} ({asset.get('name')})...")
tmp = dest + ".tmp"
data = fetch(url)
with open(tmp, "wb") as f:
    f.write(data)

actual = hashlib.sha256(data).hexdigest()
if digest and actual != digest:
    os.remove(tmp)
    print(f"Error: sha256 mismatch (got {actual}, expected {digest}).", file=sys.stderr)
    sys.exit(1)

os.replace(tmp, dest)
with open(sidecar, "w") as f:
    f.write(f"{resolved_tag} {actual}\n")
print(f"{os.path.basename(dest)} ready ({resolved_tag}): {dest}")
PY
}

if [ -z "${ELFLDR_TAG:-}" ]; then
    if [ -e "$ELFLDR_SUBMODULE/.git" ]; then
        ELFLDR_TAG="$(git -C "$ELFLDR_SUBMODULE" describe --tags --always 2>/dev/null || echo v0.28-8e1af35)"
    else
        ELFLDR_TAG="v0.28-8e1af35"
    fi
fi
download_release "$ELFLDR_REPO" "$ELFLDR_TAG" "$ELFLDR_DEST"
download_release "$LOADER_REPO" "${LOADER_TAG:-latest}" "$AUTOLOAD_DEST"
