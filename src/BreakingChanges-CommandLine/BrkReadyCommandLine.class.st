"
I am the command `ready` of the script `bin/breaking-changes`. I say whether the new version selection of Metacello can resolve a project, or each project of a list.

My exit status is
- 0 when the project resolves, or when the list was checked;
- 1 when the project does not resolve;
- 2 when I cannot say.

	(BrkReadyCommandLine with: #( 'moosetechnology/Moose' 'v13.0.0' )) project

"
Class {
	#name : 'BrkReadyCommandLine',
	#superclass : 'BrkScriptCommand',
	#category : 'BreakingChanges-CommandLine',
	#package : 'BreakingChanges-CommandLine'
}

{ #category : 'private' }
BrkReadyCommandLine >> catalogAt: aPlace [
	"The options of one project say nothing about many."

	(arguments isEmpty and: [ #( 'baseline' 'groups' ) noneSatisfy: [ :each | options includesKey: each ] ]) ifFalse: [
		BrkError signal: '--catalog takes the place of the project, its version, --baseline and --groups' ].
	^ BrkCatalog readFrom: (self contentsOf: aPlace)
]

{ #category : 'private' }
BrkReadyCommandLine >> check [
	"The clones are not those of the comparisons, which can have changed files."

	| check |
	check := BrkReadyCheck stockImage: self stockImage in: self work / 'ready' clones: self local / 'ready-clones'.
	check progress: [ :text | self say: '  ' , text ].
	check jobs: (self numberOf: 'jobs' ifNone: 3).
	check seconds: (self numberOf: 'seconds' ifNone: 300).
	^ check
]

{ #category : 'private' }
BrkReadyCommandLine >> contentsOf: aPlace [
	"A file, or an address. The Pharo of Linux gives its own libraries to the programs that it starts, and they can be too old for `curl`."

	| file run |
	(aPlace matchesRegex: 'https?\://.*') ifFalse: [
		file := (self baseFolder resolveString: aPlace) canonicalize.
		file isFile ifFalse: [ BrkError signal: 'There is no file ' , file fullName ].
		^ file contents ].
	file := self work ensureCreateDirectory / 'catalog.txt'.
	run := (BrkCommand
		        arguments: {
			        'env'.
			        '-u'.
			        'LD_LIBRARY_PATH'.
			        'curl'.
			        '-fsSL'.
			        '-o'.
			        file fullName.
			        aPlace }
		        in: self work)
		       seconds: 60;
		       run.
	run status = 0 ifFalse: [ BrkError signal: 'The list cannot be read at ' , aPlace , ': ' , run log ].
	^ file contents
]

{ #category : 'private' }
BrkReadyCommandLine >> numberOf: anOption ifNone: anInteger [

	| text |
	text := options at: anOption ifAbsent: [ ^ anInteger ].
	(text isNotEmpty and: [ (text allSatisfy: [ :each | each isDigit ]) and: [ text asInteger > 0 ] ]) ifFalse: [
		BrkError signal: ('--{1} is a number, and not {2}' format: {
			 anOption.
			 text }) ].
	^ text asInteger
]

{ #category : 'accessing' }
BrkReadyCommandLine >> optionNames [

	^ #( 'catalog' 'jobs' 'baseline' 'groups' 'seconds' 'output' 'from' 'local' 'work' )
]

{ #category : 'accessing' }
BrkReadyCommandLine >> project [

	| project |
	arguments ifEmpty: [ BrkError signal: 'Name a project, such as moosetechnology/Moose, or give a --catalog' ].
	project := BrkReadyProject named: arguments first.
	project version: (arguments at: 2 ifAbsent: [ nil ]).
	options at: 'baseline' ifPresent: [ :name | project baselineName: (name withoutPrefix: 'BaselineOf') ].
	options at: 'groups' ifPresent: [ :names | project groups: (',' split: names) asArray ].
	^ project
]

{ #category : 'running' }
BrkReadyCommandLine >> run [

	| project |
	options at: 'catalog' ifPresent: [ :place | ^ self runCatalog: place ].
	project := self project.
	self check run: { project }.
	self write: (BrkReadyProjectPage for: project) and: { project }.
	^ self statusOf: project
]

{ #category : 'running' }
BrkReadyCommandLine >> runCatalog: aPlace [
	"A project that is not ready is an answer, and not a failure of the check."

	| catalog check |
	catalog := self catalogAt: aPlace.
	check := self check.
	catalog runWith: check.
	self
		write: ((BrkCatalogPage for: catalog)
			 source: aPlace;
			 pharo: check pharo;
			 yourself)
		and: catalog projects.
	^ 0
]

{ #category : 'answer' }
BrkReadyCommandLine >> statusOf: aProject [

	aProject problem ifNotNil: [ ^ 2 ].
	^ aProject resolves
		  ifTrue: [ 0 ]
		  ifFalse: [ 1 ]
]

{ #category : 'private' }
BrkReadyCommandLine >> stockImage [
	"Of the last Pharo that is installed: only a new one can do this."

	| folder |
	folder := self local / 'pharo' / self pharoVersions last.
	^ BrkImage vm: (folder / 'vm.txt') contents trimBoth file: folder / 'Pharo.image'
]

{ #category : 'private' }
BrkReadyCommandLine >> tooMany [

	^ 'One project and its version are enough'
]

{ #category : 'running' }
BrkReadyCommandLine >> write: aPage and: projects [
	"The page is for a person, and the JSON file for a program."

	| folder file |
	self say: aPage contents.
	options at: 'output' ifAbsent: [ ^ self ].
	folder := (self baseFolder resolveString: (options at: 'output')) canonicalize.
	aPage writeIn: folder.
	file := folder / 'ready.json'.
	file ensureDelete.
	file writeStreamDo: [ :stream |
		(STON jsonWriter on: stream)
			referencePolicy: #ignore;
			prettyPrint: true;
			nextPut: (projects collect: [ :each | each asJSON ] as: Array) ].
	self say: 'The files are in ' , folder fullName
]
