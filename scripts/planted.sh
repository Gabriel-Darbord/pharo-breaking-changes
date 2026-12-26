#!/bin/sh
# Compare the planted versions, and look for exactly the breaks that they hold.
#
#   scripts/planted.sh <output folder> [<Pharo version>]
#
# Run `bin/breaking-changes install` first. Without a Pharo version, all that are
# installed are used. planted/README.md lists the changes, and the harmless twin
# of each. This script needs jq.
set -eu

home=$(cd "$(dirname "$0")/.." && pwd -P)
mkdir -p "${1:?the output folder is missing}"
output=$(cd "$1" && pwd -P)
[ $# -lt 2 ] || set -- "$1" --pharo "$2"
shift
failed=0

for folder in "$home"/planted/*/; do
	case=$(basename "$folder")
	status=0
	"$home/bin/breaking-changes" compare "${folder}old" "${folder}new" --output "$output/$case" "$@" \
		> "$output/$case.log" 2>&1 || status=$?
	if [ "$status" != 1 ]; then
		echo "failed $case: the status is $status, not 1"
		cat "$output/$case.log"
		failed=1
		continue
	fi
	for answer in "$output/$case"/pharo-*/report.json; do
		version=$(basename "$(dirname "$answer")")
		found=$output/$case/$version/found.txt
		jq -r '(.breaks[] | [.kind, .subject, .verdict, (if .public then "public" else "internal" end)]),
			(.behaviour[] | ["behaviour", .test, "", ""])
			| join(" | ")' "$answer" | LC_ALL=C sort > "$found"
		if diff "$folder/expected.txt" "$found"; then
			echo "passed $case in $version"
		else
			echo "failed $case in $version: < is expected, > is found"
			failed=1
		fi
	done
done
exit "$failed"
