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
    pages = {name for name in files if name == "index.html" or name.endswith("/index.html")}
    for name in pages:
        html = (site / name).read_text(encoding="utf-8")
        if html.count('class="md-version__current"') != 1 or f"/blob/{source}/docs/" not in html:
            raise ValueError(f"Missing handbook version or mismatched source in {name}")
    english = {name for name in pages if not name.startswith("zh-TW/")}
    translated = {name.removeprefix("zh-TW/") for name in pages if name.startswith("zh-TW/")}
    if english != translated:
        raise ValueError(f"Unpaired handbook pages: {sorted(english ^ translated)}")
    docs = json.loads((site / "search/search_index.json").read_bytes())["docs"]
    indexed = {doc["location"].split("#")[0] + "index.html" for doc in docs}
    if pages != indexed:
        raise ValueError(f"Search index differs from handbook: {sorted(pages ^ indexed)}")
    manifest.write_text(json.dumps({"source": source, "files": files}, indent=2) + "\n")
    print(f"{source}: {len(files)} files, {len(docs)} search entries")


if __name__ == "__main__":
    publish(Path("site"), os.environ["GITHUB_SHA"])
