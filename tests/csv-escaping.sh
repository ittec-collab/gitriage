#!/usr/bin/env bash
# Cover the CSV record as a whole, not just its quoted first and last fields.
set -euo pipefail
export LC_ALL=C TZ=UTC
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
repo=$(mktemp -d)
trap 'rm -rf -- "$repo"' EXIT

git init -q "$repo"
printf '%s\n' one two three four > "$repo/example.txt"
git -C "$repo" add example.txt
GIT_AUTHOR_NAME='Nima "QA", Example' GIT_AUTHOR_EMAIL=fixture@example.invalid \
GIT_COMMITTER_NAME=Fixture GIT_COMMITTER_EMAIL=fixture@example.invalid \
GIT_AUTHOR_DATE='2025-10-15T12:00:00Z' GIT_COMMITTER_DATE='2025-10-15T12:00:00Z' \
git -C "$repo" -c commit.gpgSign=false -c core.hooksPath="$repo/no-hooks" commit -qm 'test: sample'

report=$(bash "$root/gitriage.sh" --dir "$repo" --format csv --rate 7 --currency 'USD "net", estimate')
header='author,commits,added,deleted,net,files,active_days,first_commit,last_commit,share_percent,est_hours,est_payment,prs,reverts,currency'
row='"Nima ""QA"", Example",1,4,0,4,1,1,2025-10-15,2025-10-15,100.0,3,21,0,0,"USD ""net"", estimate"'
if [[ "$report" != "$header"$'\n'"$row" ]]; then
  printf 'Unexpected CSV report.\nExpected:\n%s\n%s\nActual:\n%s\n' "$header" "$row" "$report" >&2
  exit 1
fi
