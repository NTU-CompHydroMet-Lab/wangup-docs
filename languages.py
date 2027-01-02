import os
import re
import subprocess
from pathlib import Path

from mkdocs.plugins import event_priority


PAGES_ROOT = "/wangup-docs/" if os.environ.get("GITHUB_ACTIONS") else "/"


def handbook_revision():
    result = subprocess.run(
        ["git", "describe", "--tags", "--first-parent", "--long", "--always",
         "--match", "v[0-9]*", "--abbrev=40"],
        cwd=Path(__file__).parent, capture_output=True, text=True,
    )
    if result.returncode and not os.environ.get("GITHUB_ACTIONS"):
        return "preview", "main"
    result.check_returncode()
    revision = result.stdout.strip()
    if re.fullmatch(r"[0-9a-f]{40}", revision):
        return "main", revision
    tag, count, commit = revision.rsplit("-", 2)
    if not re.fullmatch(r"v[0-9]+(?:\.[0-9]+){1,2}", tag):
        raise ValueError(f"Expected a handbook tag like v1.0, got {tag!r}")
    label = tag if count == "0" else f"{tag}+{count}"
    return label, commit.removeprefix("g")


LABEL, COMMIT = handbook_revision()


@event_priority(-100)
def on_page_context(context, *, page, config, **kwargs):
    context["handbook_version"] = LABEL
    context["handbook_commit"] = COMMIT
    # The default homepage otherwise links to the domain root on both hosts.
    if page.file.norm_src_uri == "index.md":
        for language in config.extra.alternate:
            language["link"] = page.file.alternates[language["lang"]].url or "."


def on_template_context(context, *, template_name, config, **kwargs):
    # The Pages error template inherits the last article's language links.
    if template_name == "404.html":
        context["base_url"] = PAGES_ROOT
        for language in getattr(config.extra, "alternate", ()):
            language["link"] = PAGES_ROOT if language["lang"] == "en" else PAGES_ROOT + "zh-TW/"


def on_post_page(output, **kwargs):
    # Material looks for a sitemap beside each alternate. The menu already
    # points to the translated article and Portal serves no per-page sitemaps.
    return re.sub(r'<link rel="alternate" href="[^"]+" hreflang="[^"]+"\s*/?>', "", output)


@event_priority(-100)
def on_post_template(output_content, *, template_name, **kwargs):
    if template_name == "404.html":
        # The privacy plugin resolves downloaded assets from the domain root.
        return on_post_page(output_content).replace('="/assets/external/', f'="{PAGES_ROOT}assets/external/')
