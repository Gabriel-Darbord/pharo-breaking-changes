"
I am the command `compare` of the script `bin/breaking-changes`.

My exit status is
- 0 when the version number promises no more than what is true, or when no number was given and nothing public is certainly broken;
- 1 when it promises too much;
- 2 when I could not do the comparison.

	(BrkCommandLine with: #( 'v1.0.0' 'v2.0.0' '--project' '/path/to/project' )) newVersion ""'v2.0.0'""
"
Class {
	#name : 'BrkCommandLine',
	#superclass : 'BrkScriptCommand',
	#category : 'BreakingChanges-CommandLine',
	#package : 'BreakingChanges-CommandLine'
}

{ #category : 'private' }
BrkCommandLine >> checkIn: aWorkspace [

	^ (BrkCheck in: aWorkspace)
		  progress: [ :text | self say: '  ' , text ];
		  yourself
]

{ #category : 'running' }
BrkCommandLine >> folderOf: aVersion named: aName [
	"A version is a name in the Git repository of the project, or a folder."

	| folder |
	aVersion ifNil: [ ^ self project folder ].
	(self project isRepository and: [ (self project commitNamed: aVersion) isNotNil ]) ifTrue: [
		^ self project export: aVersion to: self work / aName ].
	folder := (self baseFolder resolveString: aVersion) canonicalize.
	folder exists ifFalse: [ BrkError signal: aVersion , ' is neither a version in the Git repository of the project nor a folder' ].
	^ folder
]

{ #category : 'answer' }
BrkCommandLine >> isGoingBack [
	"Whether the version to publish does not come after the old one. Then its number promises nothing."

	| old next |
	(options includesKey: 'allow') ifTrue: [ ^ false ].
	next := self numberIn: self nextName.
	old := self numberIn: self oldVersion.
	^ old isNotNil and: [ next isNotNil and: [ (next isAfter: old) not ] ]
]

{ #category : 'accessing' }
BrkCommandLine >> newVersion [
	"The files of the project as they are now, when the caller names none."

	^ arguments size > 1 ifTrue: [ arguments second ]
]

{ #category : 'answer' }
BrkCommandLine >> nextName [
	"What the caller calls the version to publish, or nil. The name of the new version often is its number."

	^ options at: 'next' ifAbsent: [ self newVersion ]
]

{ #category : 'private' }
BrkCommandLine >> numberIn: aName [

	^ aName ifNotNil: [ BrkVersionNumber from: aName ]
]

{ #category : 'accessing' }
BrkCommandLine >> oldVersion [
	"The last tag, when the caller names no version."

	^ arguments
		  ifNotEmpty: [ arguments first ]
		  ifEmpty: [ self project lastTag ifNil: [ BrkError signal: 'There is no tag before this commit. Name the old version' ] ]
]

{ #category : 'accessing' }
BrkCommandLine >> optionNames [
	"The script gives the last ones by itself."

	^ #( 'project' 'next' 'allow' 'pharo' 'output' 'baseline' 'groups' 'test-seconds' 'load-seconds' 'from' 'local' 'work' )
]

{ #category : 'accessing' }
BrkCommandLine >> project [

	^ BrkGitProject in: (self baseFolder resolveString: (self option: 'project' ifNone: [ '.' ])) canonicalize
]

{ #category : 'answer' }
BrkCommandLine >> promisedLevel [
	"What the caller wants to publish, or nil when nobody said it."

	| old next |
	options at: 'allow' ifPresent: [ :level | ^ level asSymbol ].
	next := self numberIn: self nextName.
	old := self numberIn: self oldVersion.
	^ (old isNil or: [ next isNil ]) ifFalse: [ old levelTo: next ]
]

{ #category : 'private' }
BrkCommandLine >> readNext [
	"Say what is wrong before the work of some minutes."

	options
		at: 'allow'
		ifPresent: [ :level |
		(BrkVersionNumber levels includes: level asSymbol) ifFalse: [ BrkError signal: '--allow is patch, minor or major' ] ].
	options
		at: 'next'
		ifPresent: [ :text | (BrkVersionNumber from: text) ifNil: [ BrkError signal: text , ' is not a version number' ] ]
]

{ #category : 'running' }
BrkCommandLine >> run [

	| oldFolder newFolder statuses |
	self readNext.
	oldFolder := self folderOf: self oldVersion named: 'old-files'.
	newFolder := self folderOf: self newVersion named: 'new-files'.
	statuses := self pharoVersions collect: [ :each |
			            | check |
			            check := self checkIn: (self workspaceFor: each).
			            check
				            old: oldFolder label: self oldVersion;
				            new: newFolder label: (self newVersion ifNil: [ 'the files of the project' ]).
			            self say: 'Pharo ' , each.
			            check run.
			            self write: check for: each.
			            self statusOf: check ].
	^ statuses max
]

{ #category : 'answer' }
BrkCommandLine >> statusOf: aCheck [

	aCheck advice level ifNil: [ ^ 2 ].
	self isGoingBack ifTrue: [
			self say: ('{1} is no honest number: it does not come after {2}.' format: {
						 self nextName.
						 self oldVersion }).
			^ 1 ].
	self promisedLevel ifNil: [ ^ aCheck certainBreaks ifEmpty: [ 0 ] ifNotEmpty: [ 1 ] ].
	(aCheck advice allows: self promisedLevel) ifTrue: [ ^ 0 ].
	self say: ('A {1} version promises too much.' format: { self promisedLevel }).
	^ 1
]

{ #category : 'private' }
BrkCommandLine >> tooMany [

	^ 'Two versions are enough'
]

{ #category : 'private' }
BrkCommandLine >> workspaceFor: aPharoVersion [

	| folder workspace |
	folder := self local / 'pharo' / aPharoVersion.
	workspace := BrkWorkspace
		             folder: self work / ('pharo-' , aPharoVersion)
		             stockImage: (BrkImage vm: (folder / 'vm.txt') contents trimBoth file: folder / 'Pharo.image').
	workspace clones: self local / 'clones'.
	options at: 'baseline' ifPresent: [ :name | workspace baselineName: name ].
	options at: 'groups' ifPresent: [ :names | workspace groups: (',' split: names) asArray ].
	options at: 'test-seconds' ifPresent: [ :text | workspace testSeconds: text asInteger ].
	options at: 'load-seconds' ifPresent: [ :text | workspace loadSeconds: text asInteger ].
	^ workspace
]

{ #category : 'running' }
BrkCommandLine >> write: aCheck for: aPharoVersion [

	| folder |
	self say: (BrkReport for: aCheck) contents.
	options at: 'output' ifAbsent: [ ^ self ].
	folder := (self baseFolder resolveString: (options at: 'output')) / ('pharo-' , aPharoVersion).
	BrkDocument writeAllFor: aCheck in: folder.
	self say: 'The files are in ' , folder fullName
]
