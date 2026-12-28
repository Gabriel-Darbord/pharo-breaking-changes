"
I am the folder of the clones that the resolver reads, one for each repository of GitHub: `<folder>/<owner>/<name>`.

Iceberg never asks a server again for the tags of a clone that it has, so a version published since then is not seen. And when a repository does not exist, Iceberg can wait for ever. I therefore bring each clone up to date with the command `git` before Iceberg opens it.

Several images can share me. The first one that needs a clone makes a folder in `marks`, works, and writes there how it ended. The others wait for that file. With a new `marks` for each run, each clone is brought up to date once in a run.

Iceberg writes in the repository that it opens, and takes the folder of the sources from the files that it finds there. So it never opens my clones. It opens small copies of them, in `copies`, that share the objects of the clones. Else an answer would depend on the projects that were checked before.

	(BrkCloneFolder in: 'clones' asFileReference marks: 'marks' asFileReference)
		problemOf: 'moosetechnology/Moose' ""nil""
"
Class {
	#name : 'BrkCloneFolder',
	#superclass : 'Object',
	#instVars : [
		'folder',
		'marks',
		'problems',
		'copies'
	],
	#category : 'BreakingChanges-Resolver',
	#package : 'BreakingChanges-Resolver'
}

{ #category : 'instance creation' }
BrkCloneFolder class >> in: aFileReference marks: anotherFileReference [

	^ self new setFolder: aFileReference marks: anotherFileReference
]

{ #category : 'accessing' }
BrkCloneFolder >> copies: aFileReference [

	copies := aFileReference
]

{ #category : 'accessing' }
BrkCloneFolder >> copy: aName at: aRefName [
	"Make in `copies` the repository that Iceberg opens, at a tag or a branch. Nil, or a name that nothing has, is the default branch. The clone keeps the branch of the day it was made, and only what comes from the server is up to date."

	LibC system: (String streamContents: [ :stream |
			 {
				 ('from' -> ((folder / aName) fullName , '/.git')).
				 ('copy' -> (copies / aName) fullName).
				 ('branch' -> (self defaultBranchOf: aName)).
				 ('ref' -> (aRefName ifNil: [ '' ])) } do: [ :each |
					 stream
						 nextPutAll: each key;
						 nextPut: $=;
						 nextPutAll: (self quote: each value);
						 lf ].
			 stream nextPutAll: self copyScript withUnixLineEndings ])
]

{ #category : 'private' }
BrkCloneFolder >> copyScript [
	"Iceberg fetches when it opens the copy. Its library then writes new objects in `pack`, and does not make this folder."

	^ 'mkdir -p "$copy/.git/objects/info" "$copy/.git/objects/pack" || exit 1
cd "$from" || exit 1
for each in HEAD config packed-refs refs; do
	if [ -e "$each" ]; then cp -R "$each" "$copy/.git/"; fi
done
echo "$from/objects" > "$copy/.git/objects/info/alternates"
cd "$copy" || exit 1
git update-ref "refs/heads/$branch" "refs/remotes/origin/$branch" 2> /dev/null
for each in "refs/tags/$ref" "refs/remotes/origin/$ref" "refs/remotes/origin/$branch"; do
	commit=$(git rev-parse --quiet --verify "$each^{commit}") || continue
	git update-ref --no-deref HEAD "$commit"
	break
done'
]

{ #category : 'accessing' }
BrkCloneFolder >> defaultBranchOf: aName [
	"The branch that GitHub shows first. Git writes its name in the clone."

	| file |
	file := folder / aName / '.git' / 'refs' / 'remotes' / 'origin' / 'HEAD'.
	^ file exists
		  ifTrue: [ file contents trimBoth allButFirst: 'ref: refs/remotes/origin/' size ]
		  ifFalse: [ 'master' ]
]

{ #category : 'accessing' }
BrkCloneFolder >> does: aBranchName of: aName follow: aVersionName [
	"Whether the branch has all that the version has."

	^ (LibC system: (String streamContents: [ :stream |
		    stream
			    nextPutAll: 'git -C ';
			    nextPutAll: (self quote: (folder / aName) fullName);
			    nextPutAll: ' merge-base --is-ancestor ';
			    nextPutAll: (self quote: 'refs/tags/' , aVersionName);
			    space;
			    nextPutAll: (self quote: 'refs/remotes/origin/' , aBranchName);
			    nextPutAll: ' > /dev/null 2>&1' ])) = 0
]

{ #category : 'private' }
BrkCloneFolder >> endingOf: aName [
	"Nil when all went well."

	| ending |
	ending := (self markOf: aName) / 'ending'.
	ending exists ifFalse: [ ^ 'Git did not end' ].
	^ ending contents trimBoth ifEmpty: [ nil ]
]

{ #category : 'accessing' }
BrkCloneFolder >> hasVersions: aName [

	^ (LibC system: (String streamContents: [ :stream |
		    stream
			    nextPutAll: 'git -C ';
			    nextPutAll: (self quote: (folder / aName) fullName);
			    nextPutAll: ' tag 2> /dev/null | grep -Eq "^v?[0-9]+(\.[0-9]+)+(-[0-9A-Za-z.-]*[0-9A-Za-z])?$"' ])) = 0
]

{ #category : 'testing' }
BrkCloneFolder >> isInside: aName [
	"A baseline can write any address. `..` would lead Git to a repository that is no clone of mine."

	^ ('/' split: aName) noneSatisfy: [ :each | #( '' '.' '..' ) includes: each ]
]

{ #category : 'private' }
BrkCloneFolder >> markOf: aName [

	^ marks / (aName copyReplaceAll: '/' with: '__')
]

{ #category : 'accessing' }
BrkCloneFolder >> problemOf: aName [
	"Bring the clone of `owner/name` up to date. Answer nil, or why it cannot be read."

	^ problems at: aName ifAbsentPut: [
		  (self isInside: aName)
			  ifTrue: [ self refresh: aName ]
			  ifFalse: [ 'there is no such public repository' ] ]
]

{ #category : 'private' }
BrkCloneFolder >> quote: aString [

	^ '''' , (aString copyReplaceAll: '''' with: '''\''''') , ''''
]

{ #category : 'private' }
BrkCloneFolder >> refresh: aName [

	LibC system: (self scriptFor: aName).
	^ self endingOf: aName
]

{ #category : 'private' }
BrkCloneFolder >> script [
	"Only the image that makes the folder of the mark works. A clone gets its name when it is complete, so that nobody reads half of it. GitHub asks for a name when there is no such repository. The user could have a password for it, but the answer must be the one that everybody gets. The default branch of a project can change, and a fetch does not say so. An empty repository has none, and this is no problem. The Pharo of Linux gives its own libraries to the programs that it starts, and they can be too old for Git."

	^ 'export GIT_TERMINAL_PROMPT=0 LC_ALL=C
unset LD_LIBRARY_PATH
quiet() { git -c credential.helper= "$@" >> "$mark/log" 2>&1; }
refresh() {
	if [ -d "$clone/.git" ]; then
		quiet -C "$clone" fetch --force --tags --prune --prune-tags origin || return 1
		quiet -C "$clone" remote set-head origin --auto && return 0
		grep -q "Cannot determine remote HEAD" "$mark/log" || return 1
		quiet -C "$clone" remote set-head origin --delete || true
	else
		rm -rf "$mark/clone"
		quiet clone "https://github.com/$name.git" "$mark/clone" || return 1
		mkdir -p "$(dirname "$clone")" && mv "$mark/clone" "$clone"
	fi
}
if mkdir "$mark" 2> /dev/null; then
	problem="Git cannot read it"
	for pause in 1 3 0; do
		: > "$mark/log"
		if refresh; then problem=; break; fi
		if grep -q -i -e "not found" -e "could not read Username" "$mark/log"; then
			problem="there is no such public repository"; break
		fi
		sleep $pause
	done
	reason=$(grep -m 1 "^fatal: " "$mark/log")
	if [ "$problem" = "Git cannot read it" ] && [ -n "$reason" ]; then problem="$problem: ${reason#fatal: }"; fi
	echo "$problem" > "$mark/part"
	mv "$mark/part" "$mark/ending"
else
	tries=0
	while [ ! -f "$mark/ending" ] && [ $tries -lt 1200 ]; do tries=$((tries + 1)); sleep 0.25; done
fi'
]

{ #category : 'accessing' }
BrkCloneFolder >> scriptFor: aName [
	"The commands of the shell that bring this clone up to date. A caller with many clones can run several at the same time, before it asks me. The source of a method has the line ends of old Macs, which a shell does not know."

	marks ensureCreateDirectory.
	^ String streamContents: [ :stream |
		  {
			  ('name' -> aName).
			  ('mark' -> (self markOf: aName) fullName).
			  ('clone' -> (folder / aName) fullName) } do: [ :each |
				  stream
					  nextPutAll: each key;
					  nextPut: $=;
					  nextPutAll: (self quote: each value);
					  lf ].
		  stream nextPutAll: self script withUnixLineEndings ]
]

{ #category : 'initialization' }
BrkCloneFolder >> setFolder: aFileReference marks: anotherFileReference [

	folder := aFileReference.
	marks := anotherFileReference.
	problems := Dictionary new
]
