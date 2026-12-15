#!/usr/bin/env bash
# Builds the web exports and uploads them to the server, which serves them
# under /tv/ and /mobile/ (TV_STATIC_DIR and MOBILE_STATIC_DIR).
#
#   scripts/deploy-web.sh [tv|mobile]...    both when none is given
#
# DEPLOY_HOST is an ssh destination for the admin user, default hetzner.
set -euo pipefail
cd "$(dirname "$0")/.."

host=${DEPLOY_HOST:-hetzner}
web_dir=/srv/unfairenough-web
server_url=${SERVER_URL:-https://unfairenough.emmebi.work}
# Overrides DEFAULT_LANG in the root .env.
export DEFAULT_LANG=en
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT

[ $# -gt 0 ] || set -- tv mobile
for target in "$@"; do
  case "$target" in
    tv)
      WEB_BASE_URL=/tv SERVER_URL=$server_url \
        yarn workspace @unfairenough/tv-host expo export --platform web --output-dir "$out/tv"
      rsync -az --delete "$out/tv/" "$host:$web_dir/public/"
      ;;
    mobile)
      WEB_BASE_URL=/mobile \
        yarn workspace @unfairenough/mobile expo export --platform web --output-dir "$out/mobile"
      rsync -az --delete "$out/mobile/" "$host:$web_dir/public-mobile/"
      ;;
    *)
      echo "unknown target '$target'; use tv or mobile" >&2
      exit 1
      ;;
  esac
done
