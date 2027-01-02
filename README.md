# WangUp computing documentation

This site uses MkDocs Material. The source for member, HPC and maintainer guides lives in `docs/`. Navigation and exclusions are in `mkdocs.yml`. Shared Compose examples come from `docs/snippets/`.

Publish current instructions and reusable examples here. Keep deployment scripts with their services. Track open questions, migration decisions and troubleshooting notes in the appropriate issue. Use a private issue for internal details.

## English and Traditional Chinese

Keep English in `page.md` and Taiwan Traditional Chinese in the adjacent `page.zh-TW.md`. The English URL stays unchanged. The language menu opens the same article under `zh-TW/` or switches back to English.

Link to the English Markdown filename in both versions. MkDocs resolves the translated page. Preserve fragment IDs in translated headings, for example `## 撤下網站 { #remove-a-website }`. Keep UI labels as shown in the app. Put shared code in `docs/snippets/` and exclude the snippet from navigation and the build in `mkdocs.yml`.

Add translated navigation labels in `mkdocs.yml`. If search splits a technical term, add it to `search-zh-TW.txt` and test the exact query. Run builds from the repository root.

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

## Handbook versions

The header shows the latest release tag on the first-parent history of `main`. For example, `v1.0+3` means three commits after `v1.0`. Page source and history point to the displayed build's commit and language. Use **Compare versions** to choose tags or branches on GitHub.

For a release, update the project version with `uv version`, commit the changes and create an annotated tag such as `v1.1` on that commit. Push the commit and tag together with `git push --atomic origin main refs/tags/v1.1`. A tag alone does not start the Pages workflow. Keep existing tags fixed.
