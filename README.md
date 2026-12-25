# WangUp computing documentation

This site uses MkDocs Material. The source for member, HPC and maintainer guides lives in `docs/`. Navigation and exclusions are in `mkdocs.yml`. Shared Compose examples come from `docs/snippets/`.

## Preview and check

```bash
uv sync --frozen
uv run --frozen mkdocs build --strict
uv run --frozen mkdocs serve --dev-addr 127.0.0.1:8000
```

Review changed articles, image captions, links and the search index. The privacy plugin downloads theme assets during the build. The topology source is `mermaids/infra_topo.mmd`. Refresh both the SVG in `docs/infrastructures/` and the PNG preview when the routes change.

## Publishing

The GitHub Pages workflow publishes pushes to `main`. Treat all content, including search text and unused assets, as publishable. Keep secrets, real enrollment codes and private incident logs out of this repository. Exclude unfinished pages and unused screenshots explicitly.

The authenticated Portal copy at `/docs/` is packaged separately by `wangup-ansible/portal/handbook/`. It adds the Portal return button and shared theme. Review executable assets and test the package before deploying a new Portal release.
