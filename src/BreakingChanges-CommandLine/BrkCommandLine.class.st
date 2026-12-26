"
I am the command `compare` of the script `bin/breaking-changes`. The script starts an image so:

	pharo --headless tool.image --no-default-preferences perform BrkCommandLine run: /tmp/arguments

The file holds one argument on each line. Every version of Pharo knows this `perform`, and nothing has to be registered in the image.

My exit status is
- 0 when the version number promises no more than what is true, or when no number was given and nothing public is certainly broken;
- 1 when it promises too much;
- 2 when I could not do the comparison.

	(BrkCommandLine with: #( 'v1.0.0' 'v2.0.0' '--project' '/path/to/project' )) newVersion ""'v2.0.0'""
"
Class {
	#name : 'BrkCommandLine',
	#superclass : 'Object',
	#instVars : [
		'options',
		'arguments',
		'output'
	],
	#category : 'BreakingChanges-CommandLine',
	#package : 'BreakingChanges-CommandLine'
}

{ #category : 'running' }
BrkCommandLine class >> run: aFileName [
	"Run the command that the file holds, and leave the image."

	| status |
	status := [ (self with: (aFileName asFileReference contents lines reject: [ :each | each isEmpty ])) run ]
		          on: Error
		          do: [ :error | self new fail: error ].
	(Exit status: status) signal
]

{ #category : 'instance creation' }
BrkCommandLine class >> with: someArguments [

	^ self new readArguments: someArguments
]

{ #category : 'accessing' }
BrkCommandLine >> baseFolder [
	"Where the caller stands. Names of folders begin there."

	^ (self option: 'from' ifNone: [ FileSystem workingDirectory fullName ]) asFileReference
]

{ #category : 'private' }
BrkCommandLine >> checkIn: aWorkspace [

	^ (BrkCheck in: aWorkspace)
		  progress: [ :text | self say: '  ' , text ];
		  yourself
]

{ #category : 'running' }
BrkCommandLine >> fail: anError [
	"An error of the caller needs no stack. Any other error is one of the tool."

	self say: 'breaking-changes: ' , anError messageText asString.
	(anError isKindOf: BrkError) ifFalse: [ self say: anError signalerContext shortStack ].
	^ 2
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

{ #category : 'initialization' }
BrkCommandLine >> initialize [

	super initialize.
	options := Dictionary new.
	arguments := #(  ).
	output := Stdio stdout
]

{ #category : 'answer' }
BrkCommandLine >> isGoingBack [
	"Whether the version to publish does not come after the old one. Then its number promises nothing. Two names can have the same three numbers, such as v2.0.0-beta and v2.0.0, and those are not compared."

	| old next |
	(options includesKey: 'allow') ifTrue: [ ^ false ].
	next := self numberIn: self nextName.
	old := self numberIn: self oldVersion.
	^ old isNotNil and: [ next isNotNil and: [ (next isBefore: old) or: [ self nextName = self oldVersion ] ] ]
]

{ #category : 'accessing' }
BrkCommandLine >> local [
	"The folder where the script installs the images."

	^ (self option: 'local' ifNone: [ BrkError signal: 'The option --local is missing' ]) asFileReference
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
BrkCommandLine >> option: aName ifNone: aBlock [

	^ options at: aName ifAbsent: aBlock
]

{ #category : 'accessing' }
BrkCommandLine >> optionNames [
	"The script gives the last ones by itself."

	^ #( 'project' 'next' 'allow' 'pharo' 'output' 'baseline' 'groups' 'test-seconds' 'load-seconds' 'from' 'local' 'work' )
]

{ #category : 'initialization' }
BrkCommandLine >> output: aStream [

	output := aStream
]

{ #category : 'accessing' }
BrkCommandLine >> pharoVersions [
	"All that are installed, or those that the caller chose."

	| installed chosen |
	installed := ((self local / 'pharo') directories collect: [ :each | each basename ]) sorted.
	chosen := options at: 'pharo' ifPresent: [ :text | ',' split: text ] ifAbsent: [ installed ].
	chosen do: [ :each |
			(installed includes: each) ifFalse: [
				BrkError signal: ('Pharo {1} is not installed. Run: breaking-changes install {1}' format: { each }) ] ].
	chosen ifEmpty: [ BrkError signal: 'No Pharo is installed. Run: breaking-changes install' ].
	^ chosen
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
BrkCommandLine >> readArgument: aString from: aStream [

	| name |
	(aString beginsWith: '--') ifFalse: [ ^ arguments add: aString ].
	name := aString allButFirst: 2.
	(self optionNames includes: name) ifFalse: [ BrkError signal: 'There is no option --' , name ].
	aStream atEnd ifTrue: [ BrkError signal: ('The option --{1} needs a value' format: { name }) ].
	options at: name put: aStream next
]

{ #category : 'initialization' }
BrkCommandLine >> readArguments: someArguments [

	| stream |
	arguments := OrderedCollection new.
	stream := someArguments readStream.
	[ stream atEnd ] whileFalse: [ self readArgument: stream next from: stream ].
	arguments size > 2 ifTrue: [ BrkError signal: 'Two versions are enough: ' , (' ' join: arguments) ]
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

{ #category : 'private' }
BrkCommandLine >> say: aString [
	"The standard output takes bytes."

	output
		nextPutAll: (aString withUnixLineEndings , String lf) utf8Encoded;
		flush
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

{ #category : 'accessing' }
BrkCommandLine >> work [

	^ (self option: 'work' ifNone: [ (FileLocator temp / 'breaking-changes') fullName ]) asFileReference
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
