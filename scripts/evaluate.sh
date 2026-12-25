#!/bin/sh
# Run the tool and its judges on the pairs of versions in evaluation/pairs.json.
#
#   scripts/evaluate.sh <work folder> [<part of a name>]
#
# Run `bin/breaking-changes install` first, once for each Pharo version of the pairs.
# The versions of Pharo run at the same time, and the pairs of one version one
# after the other: two images must not change the same clone of a dependency.
#
# A pair that already has a result is not run again: delete its file in
# <work folder>/results to repeat it. The last step writes evaluation/results.md
# from all the results of the folder. docs/evaluation.md explains them.
set -eu

pharo() { # script
	(cd "$work/tool" && "$vm" --headless Pharo.image --no-default-preferences st "$@")
}

run_pair() { # name
	[ ! -f "$work/results/$1.json" ] || return 0
	printf "BrkPair run: '%s' from: '%s' local: '%s' in: '%s'\n" "$1" "$pairs" "$installed" "$work" > "$work/tool/$1.st"
	if pharo --quit "$1.st" < /dev/null > "$work/logs/$1.log" 2>&1; then
		echo "done   $1"
	else
		echo "failed $1: see $work/logs/$1.log"
	fi
	rm -f "$work/tool/$1.st"
}

home=$(cd "$(dirname "$0")/.." && pwd -P)
installed=${BREAKING_CHANGES_LOCAL:-$home/local}
pairs=$home/evaluation/pairs.json
mkdir -p "${1:?the work folder is missing}"
work=$(cd "$1" && pwd -P)
part=${2:-}
version=$(cat "$installed/tool.txt")
vm=$(cat "$installed/pharo/$version/vm.txt")
mkdir -p "$work/tool" "$work/logs" "$work/results"

# The tool, with its judges.
cp "$installed/pharo/$version"/Pharo.* "$installed/pharo/$version"/*.sources "$work/tool/"
cat > "$work/tool/load.st" <<TEXT
Metacello new
	baseline: 'BreakingChanges';
	repository: 'tonel://$home/src';
	load: 'Evaluation'
TEXT
pharo --save --quit load.st > "$work/logs/load.log" 2>&1 || {
	cat "$work/logs/load.log" >&2
	exit 1
}

# The name of a pair ends with its Pharo version.
cat > "$work/tool/names.st" <<TEXT
(BrkPair readFrom: '$pairs') do: [ :each | Stdio stdout nextPutAll: each name; lf ]
TEXT
pharo --quit names.st | grep '_' | grep -F -e "$part" > "$work/names.txt"

sed 's/.*_//' "$work/names.txt" | sort -u > "$work/versions.txt"
while read -r each; do
	grep "_$each\$" "$work/names.txt" | while read -r name; do run_pair "$name"; done &
done < "$work/versions.txt"
wait

cat > "$work/tool/write.st" <<TEXT
BrkEvaluation writeFrom: '$work/results' to: '$home/evaluation/results.md'
TEXT
pharo --quit write.st
