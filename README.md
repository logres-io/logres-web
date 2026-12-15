# logres-web

The promotional sites for Logres (`https://logres.io`) and Seroni (`https://seroni.logres.io`), published by GitHub Pages.

- `index.html` is the Logres landing page and `seroni/index.html` is the Seroni landing page (static HTML/CSS, no build step). `assets/` and `tokens/` hold shared styles and SVGs; `logopack/` holds the logos.
- The documentation is a separate site, <https://docs.logres.io>, built from the
  `logres-io/docs` repository. Link to it with absolute URLs.
- `redirects.txt` maps the old `/docs/...` addresses (the documentation used to live here) to their new
  pages. `scripts/build-site.sh` turns each line into a redirect page, and `404.html` sends any other
  old `/docs/` address to the documentation home.
- `scripts/build-site.sh` assembles `_site/` (and `_site-seroni/`) and fails if the landing page links to the old local
  `docs/` tree. The Pages workflow (`.github/workflows/pages.yml`) runs it on every push to `main`.

To preview: `sh scripts/build-site.sh && python3 -m http.server -d _site 8000`.
