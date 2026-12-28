"
I am one version of a project of GitHub, and what the new version selection of Metacello says about it.

My state is one of these:
- #ready: it resolves as it is published;
- #repairable: it resolves once my repairs are made;
- #undecided: a person must decide about at least one fault;
- #unversioned: no version of it can be asked for;
- #unknown: the check could not be done, and `problem` says why.

	(BrkReadyProject named: 'moosetechnology/Moose') version: 'v13.0.0'
"
Class {
	#name : 'BrkReadyProject',
	#superclass : 'Object',
	#instVars : [
		'name',
		'version',
		'baselineName',
		'groups',
		'folder',
		'clone',
		'problem',
		'answer',
		'faults'
	],
	#category : 'BreakingChanges-Ready',
	#package : 'BreakingChanges',
	#tag : 'Ready'
}

{ #category : 'testing' }
BrkReadyProject class >> isName: aString [
	"Whether GitHub can have a repository `owner/name` with this name. The name is also a folder of the clones, so `..` must not leave it."

	| parts |
	parts := '/' split: aString.
	^ parts size = 2 and: [
		  parts allSatisfy: [ :each | (each matchesRegex: '[\w.\-]+') and: [ (#( '.' '..' ) includes: each) not ] ] ]
]

{ #category : 'instance creation' }
BrkReadyProject class >> named: aRepositoryName [
	"`owner/name`, as GitHub writes it."

	(self isName: aRepositoryName) ifFalse: [
		BrkError signal: aRepositoryName , ' is not the name of a repository of GitHub, such as moosetechnology/Moose' ].
	^ self new setName: aRepositoryName
]

{ #category : 'answer' }
BrkReadyProject >> answer: aDictionary clones: aFolder [
	"The worker wrote it."

	aDictionary at: 'crash' ifPresent: [ :text | ^ problem := 'The resolver fails: ' , text ].
	self answer: aDictionary faults: ((aDictionary at: 'faults') collect: [ :each | BrkReadyFault from: each clones: aFolder ])
]

{ #category : 'answer' }
BrkReadyProject >> answer: aDictionary faults: aCollection [

	answer := aDictionary.
	faults := aCollection
]

{ #category : 'converting' }
BrkReadyProject >> asJSON [

	^ OrderedDictionary new
		  at: 'project' put: name;
		  at: 'version' put: version;
		  at: 'baseline' put: baselineName;
		  at: 'state' put: self state asString;
		  at: 'problem' put: problem;
		  at: 'faults' put: (faults collect: [ :each | each asJSON ]);
		  at: 'pharo' put: self heldByPharo;
		  yourself
]

{ #category : 'reading' }
BrkReadyProject >> askedNames [
	"The repositories that my baselines name, in small letters."

	| regex |
	(clone isNil or: [ version isNil or: [ problem isNotNil ] ]) ifTrue: [ ^ #(  ) ].
	regex := 'github\://([^/'':]+/[^/'':]+)' asRegex.
	^ ((clone linesWith: #( 'github://' ) at: self ref in: #( '*BaselineOf*' )) flatCollect: [ :line |
		   (regex matchesIn: line third) collect: [ :each | (each allButFirst: 'github://' size) asLowercase ] ]) asSet
]

{ #category : 'accessing' }
BrkReadyProject >> baselineName [
	"Without `BaselineOf`."

	^ baselineName
]

{ #category : 'accessing' }
BrkReadyProject >> baselineName: aName [

	baselineName := aName
]

{ #category : 'reading' }
BrkReadyProject >> baselinesAmong: paths [
	"The folder with the packages, for the name of each baseline. In Tonel a class is a file, and in FileTree a folder."

	| regex found |
	regex := '(.*/)?BaselineOf[^/]+/BaselineOf([^./]+)\.class(\.st|/.*)' asRegex.
	found := Dictionary new.
	paths do: [ :each |
		(regex matches: each) ifTrue: [
			| before |
			before := regex subexpression: 2.
			found at: (regex subexpression: 3) ifAbsentPut: [
				before isEmptyOrNil
					ifTrue: [ '' ]
					ifFalse: [ before allButLast ] ] ] ].
	^ found
]

{ #category : 'reading' }
BrkReadyProject >> chooseBaselineAmong: paths [
	"The one with the name of the repository. Else the one with the shortest name: the others often add something to it."

	| found |
	found := self baselinesAmong: paths.
	found ifEmpty: [ ^ problem := 'It has no baseline' ].
	baselineName ifNil: [
		baselineName := found keys detect: [ :each | each sameAs: (name copyAfter: $/) ] ifNone: [
			                (found keys sorted: [ :one :other |
				                 one size = other size
					                 ifTrue: [ one <= other ]
					                 ifFalse: [ one size < other size ] ]) first ] ].
	folder := found at: baselineName ifAbsent: [ ^ problem := 'It has no baseline ' , baselineName ]
]

{ #category : 'accessing' }
BrkReadyProject >> faults [

	^ faults
]

{ #category : 'accessing' }
BrkReadyProject >> fileName [
	"For what the check writes about me. A version can have a slash too."

	^ (self label copyReplaceAll: '/' with: '__') copyReplaceAll: ' ' with: '__'
]

{ #category : 'accessing' }
BrkReadyProject >> groups: aCollection [
	"Without a group, the default one."

	groups := aCollection
]

{ #category : 'accessing' }
BrkReadyProject >> heldByPharo [
	"The projects I need that this Pharo has in no version: pairs of a name and an address."

	^ answer ifNil: [ #(  ) ] ifNotNil: [ answer at: 'pharo' ifAbsent: [ #(  ) ] ]
]

{ #category : 'answer' }
BrkReadyProject >> job [
	"What the worker needs to know about me."

	| job |
	job := OrderedDictionary new
		       at: 'repository' put: 'github://' , name;
		       at: 'version' put: version;
		       at: 'project' put: baselineName;
		       at: 'groups' put: groups asArray;
		       yourself.
	folder isEmptyOrNil ifFalse: [ job at: 'folder' put: folder ].
	^ job
]

{ #category : 'accessing' }
BrkReadyProject >> label [

	^ version ifNil: [ name ] ifNotNil: [ name , ' ' , version ]
]

{ #category : 'accessing' }
BrkReadyProject >> name [

	^ name
]

{ #category : 'reading' }
BrkReadyProject >> newestVersionAmong: tags [
	"With the usual spelling, when there is one. A lone number is more often a date. A version such as `v2.0.0-beta` counts when there is no other. Nil when no tag is a version."

	#( 'v\d+\.\d+\.\d+' 'v?\d+\.\d+(\.\d+)?' 'v?\d+\.\d+\.\d+-[0-9A-Za-z.\-]*[0-9A-Za-z]' ) do: [ :pattern |
		| regex |
		regex := pattern asRegex.
		(tags select: [ :each | regex matches: each ]) ifNotEmpty: [ :versions |
			^ versions
				  sort: [ :one :other | (BrkVersionNumber from: one) isAfter: (BrkVersionNumber from: other) ];
				  first ] ].
	^ nil
]

{ #category : 'printing' }
BrkReadyProject >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self label;
		space;
		nextPutAll: self state;
		nextPut: $)
]

{ #category : 'accessing' }
BrkReadyProject >> problem [
	"Why I could not be checked, or nil."

	^ problem
]

{ #category : 'accessing' }
BrkReadyProject >> problem: aString [

	problem := aString
]

{ #category : 'reading' }
BrkReadyProject >> readIn: aFolder [
	"Choose my version and my baseline in my clone, when the caller did not."

	clone := BrkGitProject in: aFolder / name.
	version ifNil: [ version := self newestVersionAmong: clone tags ].
	version ifNil: [ ^ self ].
	(clone commitNamed: self ref) ifNil: [ ^ problem := 'It has no version ' , version ].
	self chooseBaselineAmong: (clone pathsAt: self ref)
]

{ #category : 'reading' }
BrkReadyProject >> ref [
	"A branch can have the same name as a tag."

	^ 'refs/tags/' , version
]

{ #category : 'accessing' }
BrkReadyProject >> repairs [
	"One for each place and text: two faults can have the same one."

	| found |
	found := OrderedDictionary new.
	faults do: [ :fault |
		fault repairs do: [ :each |
			found
				at: {
					each place.
					each text }
				ifAbsentPut: [ each ] ] ].
	^ found values
]

{ #category : 'testing' }
BrkReadyProject >> resolves [

	^ answer isNotNil and: [ answer at: 'resolves' ]
]

{ #category : 'initialization' }
BrkReadyProject >> setName: aRepositoryName [

	name := aRepositoryName.
	groups := #(  ).
	faults := #(  )
]

{ #category : 'accessing' }
BrkReadyProject >> state [

	problem ifNotNil: [ ^ #unknown ].
	version ifNil: [ ^ #unversioned ].
	answer ifNil: [ ^ #unknown ].
	self resolves ifTrue: [ ^ #ready ].
	^ (answer at: 'resolvesOnceRepaired')
		  ifTrue: [ #repairable ]
		  ifFalse: [ #undecided ]
]

{ #category : 'accessing' }
BrkReadyProject >> version [

	^ version
]

{ #category : 'accessing' }
BrkReadyProject >> version: aName [
	"A tag. Nil takes the newest version."

	version := aName
]
