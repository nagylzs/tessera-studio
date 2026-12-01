#!/usr/bin/env bash
# Builds the web version as it is hosted: tool/web_site.sh [base-href]
# (default /tessera-studio/app/, where nagylzs.eu serves it). The result,
# build/web, asks nothing of any other site (web/flutter_bootstrap.js):
#  - CanvasKit and Roboto come with the build (--no-web-resources-cdn);
#  - fonts/ holds every font the engine may fetch for glyphs the bundled
#    ones lack (Japanese and Chinese among the app's languages, anything in
#    the user's data), named as in the engine's own list in main.dart.js.
#    They are Google's Noto fonts (SIL OFL 1.1), downloaded once from
#    fonts.gstatic.com into ~/.cache/tessera-studio/web-fonts;
#  - demo/ holds the demo files of store/screenshots/demo, for links like
#    ?open=demo/Sales%20by%20quarter.tsnp.
set -euo pipefail
cd "$(dirname "$0")/.."

base=${1:-/tessera-studio/app/}
cache=${XDG_CACHE_HOME:-$HOME/.cache}/tessera-studio/web-fonts

rm -rf build/flutter_assets build/web
flutter build web --release --no-web-resources-cdn --base-href "$base"

mkdir -p "$cache"
grep -oE '"[a-z0-9]+/v[0-9]+/[A-Za-z0-9_.-]+\.(woff2|ttf|otf)"' \
  build/web/main.dart.js | tr -d '"' | sort -u > build/web-fonts.txt
count=$(wc -l < build/web-fonts.txt)
[ "$count" -gt 100 ] || { echo "only $count fallback fonts found" >&2; exit 1; }

fetch() {
  local target="$1/$2"
  [ -s "$target" ] && return 0
  mkdir -p "$(dirname "$target")"
  curl -fsS --retry 3 -o "$target.part" "https://fonts.gstatic.com/s/$2"
  mv "$target.part" "$target"
}
export -f fetch
xargs -P 6 -I{} bash -c 'fetch "$0" "$1"' "$cache" {} < build/web-fonts.txt

mkdir -p build/web/fonts build/web/demo
while read -r font; do
  mkdir -p "build/web/fonts/$(dirname "$font")"
  cp "$cache/$font" "build/web/fonts/$font"
done < build/web-fonts.txt
{
  echo "The fonts in this folder are Google's Noto fonts, as Flutter's web"
  echo "engine names them. They are licensed under the SIL Open Font License,"
  echo "version 1.1:"
  echo
  sed -n '/SIL OPEN FONT LICENSE/,$p' assets/fonts/OFL.txt
} > build/web/fonts/OFL.txt
cp store/screenshots/demo/* build/web/demo/

echo "build/web: $count fallback fonts, $(du -sh build/web | cut -f1)"
