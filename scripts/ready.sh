#!/bin/sh
# Check a short list of real projects, from the installation to the answer.
#
#   scripts/ready.sh <output folder>
#
# Run `bin/breaking-changes install 15` first. This script needs jq, and the
# network. What a project needs changes when others publish a version, so this looks
# only for what stays true.
set -eu

home=$(cd "$(dirname "$0")/.." && pwd -P)
mkdir -p "${1:?the output folder is missing}"
output=$(cd "$1" && pwd -P)
failed=0

cat > "$output/projects.txt" <<LIST
# One that needs no other project, a big one, and one that does not exist.
pharo-contributions/OrderPreservingDictionary v1.6.2
moosetechnology/Moose v13.0.0
moosetechnology/there-is-no-such-project
LIST

# find <the project> <the states that are right, for a regular expression>
find() {
	state=$(jq -r --arg name "$1" '.[] | select(.project == $name) | .state' "$output/ready.json")
	if printf '%s\n' "$state" | grep -Eqx "$2"; then
		echo "passed: $1 is $state"
	else
		echo "failed: $1 is $state, not $2"
		failed=1
	fi
}

"$home/bin/breaking-changes" ready --catalog "$output/projects.txt" --output "$output"

find pharo-contributions/OrderPreservingDictionary ready
find moosetechnology/Moose 'ready|repairable|undecided'
find moosetechnology/there-is-no-such-project unknown
exit "$failed"
