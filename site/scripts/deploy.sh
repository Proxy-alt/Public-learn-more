#!/bin/sh
# Builds the site for each project in deploy-targets.csv and publishes it there. Each row
# is a provider and its projects: firebase,proj1,proj2,proj3
#
#   scripts/deploy.sh               every project
#   scripts/deploy.sh proj1 proj2   only these
#   scripts/deploy.sh --dry-run     print what would happen
#
# Sign in to each host's CLI first, or set the token it reads: FIREBASE_TOKEN,
# NETLIFY_AUTH_TOKEN or CLOUDFLARE_API_TOKEN. One failed target doesn't stop the others.
set -u
cd "$(dirname "$0")/.."

TARGETS=deploy-targets.csv
dry_run=false
if [ "${1:-}" = "--dry-run" ]; then
    dry_run=true
    shift
fi

if [ ! -f "$TARGETS" ]; then
    echo "No $TARGETS file. Copy deploy-targets.example.csv to $TARGETS and edit it." >&2
    exit 2
fi

# One "project provider project url" line per project, or an "ERROR message" line. The project
# comes twice because the name and the id are separate columns below.
read_targets() {
    awk -F, '
        function trim(text) { gsub(/^[ \t\r]+|[ \t\r]+$/, "", text); return text }
        /^[ \t\r]*(#|$)/ { next }
        {
            provider = trim($1)
            if (provider == "firebase") suffix = ".web.app"
            else if (provider == "netlify") suffix = ".netlify.app"
            else if (provider == "cloudflare") suffix = ".pages.dev"
            else { print "ERROR line " NR ": unknown provider \"" provider "\" (use firebase, netlify or cloudflare)"; next }
            count = 0
            for (i = 2; i <= NF; i++) {
                cell = trim($i)
                if (cell == "") continue  # spreadsheets pad short rows with empty cells
                count++
                project = cell
                url = ""
                split_at = index(cell, "=")
                if (split_at) {
                    project = trim(substr(cell, 1, split_at - 1))
                    url = trim(substr(cell, split_at + 1))
                    if (url !~ /^https:\/\/[^ \t]+$/) { print "ERROR line " NR ": " project " needs an https:// address, got \"" url "\""; continue }
                } else {
                    url = "https://" project suffix
                }
                if (project !~ /^[A-Za-z0-9][A-Za-z0-9._-]*$/) { print "ERROR line " NR ": invalid project \"" project "\""; continue }
                if (seen[provider SUBSEP project]++) { print "ERROR line " NR ": " provider " project " project " is listed twice"; continue }
                print project, provider, project, url
            }
            if (count == 0) print "ERROR line " NR ": " provider " has no projects"
        }
    ' "$TARGETS"
}

selected=$(read_targets)
problems=$(printf '%s\n' "$selected" | sed -n 's/^ERROR //p')
if [ -n "$problems" ]; then
    printf '%s\n' "$problems" >&2
    exit 2
fi

if [ $# -gt 0 ]; then
    for name in "$@"; do
        if ! printf '%s\n' "$selected" | awk -v n="$name" '$1 == n { found = 1 } END { exit !found }'; then
            echo "No project named $name in $TARGETS." >&2
            exit 2
        fi
    done
    selected=$(printf '%s\n' "$selected" | awk -v wanted=" $* " 'index(wanted, " " $1 " ")')
fi

if [ -z "$selected" ]; then
    echo "$TARGETS lists no projects." >&2
    exit 2
fi

publish() {
    case "$1" in
        firebase) npx --yes firebase-tools deploy --only hosting --config firebase.site.json --project "$2" --non-interactive ;;
        netlify) npx --yes netlify-cli deploy --dir dist --prod --site "$2" ;;
        cloudflare)
            # Cloudflare Pages rejects files over 25 MiB, and some games have them.
            large=$(find dist -type f -size +25M | wc -l | tr -d ' ')
            if [ "$large" -gt 0 ]; then
                echo "dist has $large files over Cloudflare Pages' 25 MiB limit; host the games elsewhere or use another provider." >&2
                return 1
            fi
            npx --yes wrangler pages deploy dist --project-name "$2" --branch main
            ;;
    esac
}

failed=""
succeeded=""
while read -r name provider project url <&3; do
    echo "==> $name: $provider $project ($url)"
    if $dry_run; then
        continue
    fi
    if SITE_URL="$url" scripts/assemble.sh && publish "$provider" "$project" </dev/null; then
        succeeded="$succeeded $name"
    else
        echo "==> $name failed" >&2
        failed="$failed $name"
    fi
done 3<<TARGET_LINES
$selected
TARGET_LINES

$dry_run && exit 0

echo
echo "Deployed:${succeeded:- none}"
if [ -n "$failed" ]; then
    echo "Failed:$failed" >&2
    exit 1
fi
