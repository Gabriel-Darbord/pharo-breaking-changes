"
I am the folder of the clones that Iceberg reads, one for each repository of GitHub: `<folder>/<owner>/<name>`.

Iceberg never asks a server again for the tags of a clone that it has, so a version published since then is not seen. And when a repository does not exist, Iceberg can wait for ever. I therefore bring each clone up to date with the command `git` before Iceberg opens it.

Several images can share me. The first one that needs a clone makes a folder in `marks`, works, and writes there how it ended. The others wait for that file. With a new `marks` for each run, each clone is brought up to date once in a run.

	(BrkCloneFolder in: 'clones' asFileReference marks: 'marks' asFileReference)
		problemOf: 'moosetechnology/Moose' ""nil""
"
Class {
	#name : 'BrkCloneFolder',
	#superclass : 'Object',
	#instVars : [
		'folder',
		'marks',
		'problems'
	],
	#category : 'BreakingChanges-Resolver',
	#package : 'BreakingChanges-Resolver'
}

{ #category : 'instance creation' }
BrkCloneFolder class >> in: aFileReference marks: anotherFileReference [

	^ self new setFolder: aFileReference marks: anotherFileReference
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
			    nextPutAll: ' tag 2> /dev/null | grep -Eq "^v?[0-9]+(\.[0-9]+)+$"' ])) = 0
]

{ #category : 'private' }
BrkCloneFolder >> markOf: aName [

	^ marks / (aName copyReplaceAll: '/' with: '__')
]

{ #category : 'accessing' }
BrkCloneFolder >> problemOf: aName [
	"Bring the clone of `owner/name` up to date. Answer nil, or why it cannot be read."

	^ problems at: aName ifAbsentPut: [ self refresh: aName ]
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
	"Only the image that makes the folder of the mark works. A clone gets its name when it is complete, so that nobody reads half of it. GitHub asks for a name when there is no such repository. The user could have a password for it, but the answer must be the one that everybody gets. An empty repository has no default branch to find, and this is no problem."

	^ 'export GIT_TERMINAL_PROMPT=0
quiet() { git -c credential.helper= "$@" >> "$mark/log" 2>&1; }
refresh() {
	if [ -d "$clone/.git" ]; then
		quiet -C "$clone" fetch --force --tags --prune --prune-tags origin || return 1
		quiet -C "$clone" rev-parse --verify origin/HEAD || quiet -C "$clone" remote set-head origin --auto || true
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
