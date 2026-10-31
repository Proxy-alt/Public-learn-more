#!/bin/sh
# Builds the pages, then adds every static folder at the URL it has always had.
set -eu
cd "$(dirname "$0")/.."
ROOT=$(cd .. && pwd)

swift run swift-astro build

rsync -a --exclude .git --exclude .github --exclude .claude --exclude .gitignore --exclude .DS_Store --exclude /site --exclude /public \
    --exclude /index.html --exclude /library.html --exclude /settings.html --exclude /export.html \
    --exclude /loading.html --exclude /404.html --exclude /play/index.html \
    --exclude /legal/ "$ROOT/" dist/

# Pages link to games at /files/, which live in public/files/.
# secure_storage_data.txt is an unused data file, not part of the game.
rsync -a --exclude .DS_Store --exclude secure_storage_data.txt "$ROOT/public/" dist/

# Old addresses keep working on hosts without redirects, such as GitHub Pages.
for page in library settings export loading; do
    cp "dist/$page/index.html" "dist/$page.html"
done
cp dist/legal/Privacy/index.html dist/legal/Privacy.html
cp dist/legal/cookie/index.html dist/legal/cookie.html

# For local testing with `npx serve dist`: its clean URLs drop queries and break games' relative paths.
printf '{ "cleanUrls": ["!**/*.html"] }\n' > dist/serve.json

# Skerry's default policy forbids JavaScript, and these pages need it.
rm -f dist/_headers
