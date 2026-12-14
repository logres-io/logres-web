#!/bin/sh
# Assembles the published Logres (logres.io) site into _site/ (or $1) and
# the Tarva (tarva.logres.io) site into _site-tarva/ (or $2):
#
#   index.html, 404.html, assets/, tokens/, CNAME   the promotional site
#   docs/**                                         redirect pages from redirects.txt
#
# POSIX sh; needs only grep, sed, mkdir and cp. Run it from anywhere: scripts/build-site.sh

set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
out=${1:-"$root/_site"}
tarva_out=${2:-"$root/_site-tarva"}
docs_host=https://docs.logres.io

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

cd "$root"

if grep -nE '(href|src)="docs/' index.html >/dev/null 2>&1; then
  grep -nE '(href|src)="docs/' index.html >&2
  fail "index.html links to the old local docs/ tree; link to $docs_host instead"
fi
grep -q "$docs_host" index.html || fail "index.html does not link to $docs_host"
grep -q "$docs_host" tarva/index.html || fail "tarva/index.html does not link to $docs_host"

rm -rf "$out" "$tarva_out"
mkdir -p "$out" "$tarva_out"

cp index.html 404.html CNAME workflows-ui.png "$out/"
cp -R assets tokens "$out/"
if [ -d logopack ]; then cp -R logopack "$out/logopack"; fi
: > "$out/.nojekyll"

cp tarva/index.html tarva/404.html tarva/CNAME tarva/workflows-ui.png "$tarva_out/"
cp -R tarva/assets tarva/tokens "$tarva_out/"
cp assets/site.css "$tarva_out/assets/site.css"
: > "$tarva_out/.nojekyll"

count=0
while read -r old new rest; do
  case $old in '' | '#'*) continue ;; esac
  [ -n "${new:-}" ] || fail "redirects.txt: '$old' has no target"
  [ -z "${rest:-}" ] || fail "redirects.txt: '$old' has more than two fields"
  case $new in
    /*/ | /) ;;
    *) fail "redirects.txt: target '$new' must start and end with '/'" ;;
  esac
  target=$docs_host$new
  page=$out/docs/$old.html
  mkdir -p "$(dirname "$page")"
  cat > "$page" <<PAGE
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>This page has moved</title>
<meta name="robots" content="noindex">
<link rel="canonical" href="$target">
<meta http-equiv="refresh" content="0; url=$target">
<script>location.replace("$target" + location.hash);</script>
</head>
<body>
<p>The documentation has moved to Logres Docs. This page is now at <a href="$target">$target</a>.</p>
</body>
</html>
PAGE
  count=$((count + 1))
done < redirects.txt

[ "$count" -gt 0 ] || fail "redirects.txt produced no redirect pages"
[ -f "$out/docs/index.html" ] || fail "redirects.txt has no 'index' line for /docs/ itself"

printf 'sites assembled: %s (%d redirects) and %s (tarva.logres.io)\n' "$out" "$count" "$tarva_out"
