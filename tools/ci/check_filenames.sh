#!/bin/bash
# Checks the names of files added or renamed between two commits.
#   Rule 1: every path uses only safe characters: ^[A-Za-z0-9_./!~-]+$
#   Rule 2: new .dm files are lowercase snake_case (a leading ! or _ is allowed for load order).
# Files that already exist are not checked, so old names don't fail every PR.
# Anything under tgui/.yarn/ is skipped.
#
# Usage: tools/ci/check_filenames.sh <base> [<head>]
#   In CI on a pull_request merge commit: tools/ci/check_filenames.sh HEAD^1 HEAD
set -euo pipefail

base="${1:?usage: check_filenames.sh <base> [<head>]}"
head="${2:-HEAD}"

safe_path='^[A-Za-z0-9_./!~-]+$'
snake_dm='^[!_]*[a-z0-9_]+\.dm$'

st=0
count=0

while IFS= read -r -d '' path; do
	# Yarn's own vendored files (e.g. plugins/@yarnpkg/...) are named by yarn, not by us.
	if [[ "$path" == tgui/.yarn/* ]]; then
		continue
	fi
	count=$((count + 1))
	if ! LC_ALL=C grep -qE "$safe_path" <<< "$path"; then
		echo "::error file=$path::Unsafe characters in path '$path'. Only A-Z a-z 0-9 _ . / ! ~ - are allowed (no spaces)."
		st=1
	fi
	if [[ "$path" == *.dm ]]; then
		name="${path##*/}"
		if ! LC_ALL=C grep -qE "$snake_dm" <<< "$name"; then
			echo "::error file=$path::New .dm file '$name' must be lowercase snake_case, e.g. 'my_new_file.dm'."
			st=1
		fi
	fi
done < <(git -c core.quotepath=off diff --name-only -z --no-renames --diff-filter=A "$base" "$head")

echo "Checked $count new file(s)."
if [ $st = 1 ]; then
	echo "ERROR: Bad file names found, see above."
fi
exit $st
