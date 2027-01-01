import os
import re

from mkdocs.plugins import event_priority


PAGES_ROOT = "/wangup-docs/" if os.environ.get("GITHUB_ACTIONS") else "/"


@event_priority(-100)
def on_page_context(context, *, page, config, **kwargs):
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
