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
import hashlib, json, os, sys, time, urllib.request, gzip, re, urllib.parse

repo, tag, dest = sys.argv[1], sys.argv[2], sys.argv[3]
sidecar = dest + ".sha256"

def sha256_of(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()

# Always resolve the pinned release and its published checksum. An old sidecar
# alone is not sufficient evidence that a cached file is the intended dependency.
if tag == "latest":
    raise SystemExit("An explicit dependency release tag is required; latest is not allowed")

def fetch(url, attempts=5):
    last = None
    headers = {
        "User-Agent": "ps5-nexus-webkit-build",
        "Accept-Encoding": "gzip",
    }
    token = os.environ.get("GITHUB_TOKEN") or os.environ.get("GH_TOKEN")
    for i in range(attempts):
        request_headers = dict(headers)
        if token and urllib.parse.urlparse(url).hostname == "api.github.com":
            request_headers["Authorization"] = f"Bearer {token}"
        req = urllib.request.Request(url, headers=request_headers)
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
    print(f"Error: could not fetch release {tag} for {repo} ({exc}).", file=sys.stderr)
    sys.exit(1)

resolved_tag = release.get("tag_name")
if resolved_tag != tag:
    raise SystemExit("Release metadata does not match the requested pinned tag")
ext = os.path.splitext(dest)[1]
assets = [a for a in release.get("assets", []) if a.get("name", "").endswith(ext)]
if len(assets) != 1:
    raise SystemExit(f"Expected one unambiguous {ext} asset in {repo}@{tag}")
asset = assets[0]
if repo == "Edigax/PS5-Nexus-Loader":
    expected_name = tag + ".elf"
    if asset["name"] != expected_name:
        raise SystemExit(f"Expected pinned Loader asset {expected_name}")

published = asset.get("digest") or ""
digest = published[7:].lower() if published.startswith("sha256:") else ""
if not re.fullmatch(r"[0-9a-f]{64}", digest):
    checksum_asset = next((a for a in release.get("assets", []) if a.get("name") == "sha256sums.txt"), None)
    if not checksum_asset:
        raise SystemExit("Missing published SHA-256 digest and sha256sums.txt; refusing unchecked dependency")
    entries = []
    for line in fetch(checksum_asset["browser_download_url"]).decode("ascii").splitlines():
        parts = line.split()
        if len(parts) == 2 and parts[1].lstrip("*") == asset["name"]:
            entries.append(parts[0].lower())
    if len(entries) != 1 or not re.fullmatch(r"[0-9a-f]{64}", entries[0]):
        raise SystemExit("Missing, invalid, or duplicate asset checksum")
    digest = entries[0]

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
if actual != digest:
    os.remove(tmp)
    print(f"Error: sha256 mismatch (got {actual}, expected {digest}).", file=sys.stderr)
    sys.exit(1)

os.replace(tmp, dest)
with open(sidecar, "w") as f:
    f.write(f"{resolved_tag} {actual}\n")
print(f"{os.path.basename(dest)} ready ({resolved_tag}): {dest}")
PY
}

# Explicit, tested dependency identities; do not silently follow latest.
download_release "$ELFLDR_REPO" "v0.28-8e1af35" "$ELFLDR_DEST"
download_release "$LOADER_REPO" "ps5-nexus-loader-v1.0.1" "$AUTOLOAD_DEST"
