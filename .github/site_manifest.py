"""Record the source revision and the exact output of the MkDocs build."""

import hashlib
import json
import os
from pathlib import Path
import re


def publish(site, source):
    if not re.fullmatch("[0-9a-f]{40}", source):
        raise ValueError("Expected a full source commit ID")
    manifest = site / "build-info.json"
    if manifest.exists():
        raise ValueError("Start with a clean build")
    files = {}
    for path in sorted(site.rglob("*")):
        if path.is_symlink():
            raise ValueError("Unexpected symlink in the build")
        if path.is_file():
            files[path.relative_to(site).as_posix()] = hashlib.sha256(path.read_bytes()).hexdigest()
    required = {"index.html", "user-guide/onboard/access/index.html", "search/search_index.json"}
    if not required <= files.keys() or not any(name.endswith(".js") for name in files):
        raise ValueError("Missing guide, search index or scripts")
    docs = json.loads((site / "search/search_index.json").read_bytes())["docs"]
    if not docs or not any(doc["location"] == "user-guide/onboard/access/" for doc in docs):
        raise ValueError("Access guide is missing from the search index")
    manifest.write_text(json.dumps({"source": source, "files": files}, indent=2) + "\n")
    print(f"{source}: {len(files)} files, {len(docs)} search entries")


if __name__ == "__main__":
    publish(Path("site"), os.environ["GITHUB_SHA"])
