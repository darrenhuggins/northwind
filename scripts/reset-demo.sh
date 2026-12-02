#!/usr/bin/env bash
# Reset the repo after a Novus discovery demo so the next run starts from a clean first scan.
#
#   scripts/reset-demo.sh             show what would change, then ask before doing it
#   scripts/reset-demo.sh --yes       do it without asking
#   scripts/reset-demo.sh --dry-run   only show what would change
#   scripts/reset-demo.sh --repo owner/name   act on another repo (default: this checkout's repo)
#
# What it does (the repo side only):
#   1. closes every open pull request raised by Novus (never merges one)
#   2. deletes the remote novus/* branches
#   3. checks that main has no analytics code, and exits non-zero if it does
# What it cannot do: deactivate the app in Novus. Do that in the Novus app settings (see README, "Demo cycle").
set -euo pipefail

REPO=""; DRY=0; YES=0
while [[ $# -gt 0 ]]; do case "$1" in
  --repo) REPO="$2"; shift;;
  --dry-run) DRY=1;;
  --yes) YES=1;;
  -h|--help) sed -n '2,14p' "$0"; exit 0;;
  *) echo "Unknown option: $1" >&2; exit 2;;
esac; shift; done
[[ -n "$REPO" ]] || REPO="$(gh repo view --json nameWithOwner --jq .nameWithOwner)"

echo "Repo: $REPO"

# 1. Open PRs from Novus: by author, or by a novus/ head branch (covers a renamed bot).
PRS="$(gh pr list --repo "$REPO" --state open --limit 100 --json number,title,author,headRefName \
  --jq '.[] | select(.author.login=="app/novus-by-pendo" or (.headRefName|startswith("novus/"))) | "\(.number)\t\(.headRefName)\t\(.title)"')"
# 2. Remote novus/* branches.
BRANCHES="$(gh api "repos/$REPO/git/matching-refs/heads/novus/" --jq '.[].ref | sub("^refs/heads/";"")')"

echo; echo "Open Novus PRs to close (not merged):"; [[ -n "$PRS" ]] && echo "$PRS" | sed 's/^/  #/' || echo "  none"
echo "Branches to delete:"; [[ -n "$BRANCHES" ]] && echo "$BRANCHES" | sed 's/^/  /' || echo "  none"

# 3. main must be bare. Looks for the install snippet and SDK calls, not for the word "pendo" (comments are fine).
DEFAULT="$(gh repo view "$REPO" --json defaultBranchRef --jq .defaultBranchRef.name)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
gh api "repos/$REPO/tarball/$DEFAULT" > "$TMP/main.tgz"
tar -xzf "$TMP/main.tgz" -C "$TMP"
LEAKS="$(grep -rnE --exclude-dir=node_modules --exclude-dir=dist --exclude='package-lock.json' --exclude='reset-demo.sh' \
  'cdn\.pendo\.io|window\.pendo|pendo\.(initialize|identify|updateOptions|track|trackAgent|clearSession)\(|@pendo/' "$TMP"/*/ 2>/dev/null | sed "s#$TMP/[^/]*/##" || true)"
echo; if [[ -z "$LEAKS" ]]; then echo "Check: $DEFAULT has no analytics code. OK"; else echo "Check FAILED: $DEFAULT contains analytics code:"; echo "$LEAKS" | sed 's/^/  /'; fi

(( DRY )) && { echo; echo "Dry run: nothing changed."; [[ -z "$LEAKS" ]]; exit; }
if [[ -z "$PRS$BRANCHES" ]]; then echo; echo "Nothing to clean up."; [[ -z "$LEAKS" ]]; exit; fi
if (( ! YES )); then read -r -p $'\nClose these PRs and delete these branches? (yes/no) ' a; [[ "$a" == "yes" ]] || { echo "Cancelled."; exit 0; }; fi

if [[ -n "$PRS" ]]; then
  while IFS=$'\t' read -r n _; do gh pr close "$n" --repo "$REPO" >/dev/null && echo "Closed #$n"; done <<< "$PRS"
fi
if [[ -n "$BRANCHES" ]]; then
  while read -r b; do gh api -X DELETE "repos/$REPO/git/refs/heads/$b" >/dev/null && echo "Deleted $b"; done <<< "$BRANCHES"
fi
echo; echo "Done. Remaining step, by hand: deactivate the app in Novus settings."
[[ -z "$LEAKS" ]]
