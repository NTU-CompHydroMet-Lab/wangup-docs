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

The workflow builds once in strict mode and publishes the checked site to `gh-pages`. The generated `build-info.json` records the full source commit and SHA-256 of each build file. To check it locally after a clean build, run `GITHUB_SHA=$(git rev-parse HEAD) uv run --frozen python .github/site_manifest.py`.

The member Portal imports the published site separately. Articles can update automatically. Changes to scripts, styles, SVGs or theme markup may require an additional review before they appear in the Portal.
