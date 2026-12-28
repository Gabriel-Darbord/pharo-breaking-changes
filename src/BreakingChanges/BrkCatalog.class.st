"
I am a list of projects to check. My text is the JSON of https://github.com/guillep/pharo-catalog, or one line for each project, with its version when it is not the newest one:

	# a remark
	moosetechnology/Moose v13.0.0
	pharo-contributions/XML-XMLParser

Projects that others need come first. I read that in the baselines: one project needs another when it names its repository, or when a project that it needs does.

	(BrkCatalog readFrom: 'moosetechnology/Moose v13.0.0') projects
"
Class {
	#name : 'BrkCatalog',
	#superclass : 'Object',
	#instVars : [
		'projects',
		'needs',
		'leftOut'
	],
	#category : 'BreakingChanges-Ready',
	#package : 'BreakingChanges',
	#tag : 'Ready'
}

{ #category : 'instance creation' }
BrkCatalog class >> projectsInLines: aString [

	^ ((aString lines collect: [ :each | (each copyUpTo: $#) trimBoth ]) reject: [ :each | each isEmpty ]) collect: [ :each |
		  | parts |
		  parts := each substrings.
		  parts size > 2 ifTrue: [ BrkError signal: 'A line of the catalog has a name and a version, and no more: ' , each ].
		  (BrkReadyProject named: parts first)
			  version: (parts at: 2 ifAbsent: [ nil ]);
			  yourself ]
]

{ #category : 'instance creation' }
BrkCatalog class >> readFrom: aString [

	^ (aString trimBoth beginsWith: '{')
		  ifTrue: [ self readJSON: aString ]
		  ifFalse: [ self new setProjects: (self projectsInLines: aString) leftOut: #(  ) ]
]

{ #category : 'instance creation' }
BrkCatalog class >> readJSON: aString [
	"The resolver can only be asked about repositories of GitHub. The addresses of the others are kept, for the report."

	| regex projects leftOut |
	regex := 'https\://github\.com/([\w.\-]+/[\w.\-]+)/?' asRegex.
	projects := OrderedCollection new.
	leftOut := OrderedCollection new.
	((STONJSON fromString: aString) at: 'projects') do: [ :each |
		| address |
		address := (each at: 'repository_url' ifAbsent: [ nil ]) ifNil: [ 'a project without an address' ].
		(regex matches: address)
			ifTrue: [ projects add: (BrkReadyProject named: ((regex subexpression: 2) withoutSuffix: '.git')) ]
			ifFalse: [ leftOut add: address ] ].
	^ self new setProjects: projects leftOut: leftOut
]

{ #category : 'accessing' }
BrkCatalog >> heldByPharo [
	"What this Pharo has in no version, with the projects that need it."

	| held |
	held := Dictionary new.
	projects do: [ :project |
		project heldByPharo do: [ :pair | (held at: pair ifAbsentPut: [ OrderedCollection new ]) add: project ] ].
	^ held associations sorted: [ :one :other |
		  one value size = other value size
			  ifTrue: [ one key first <= other key first ]
			  ifFalse: [ one value size > other value size ] ]
]

{ #category : 'accessing' }
BrkCatalog >> in: aState [

	^ projects select: [ :each | each state = aState ]
]

{ #category : 'accessing' }
BrkCatalog >> leftOut [
	"The addresses that are not on GitHub."

	^ leftOut
]

{ #category : 'accessing' }
BrkCatalog >> needersOf: aProject [
	"How many other projects need it."

	| name |
	name := aProject name asLowercase.
	^ needs keys count: [ :each | each ~= name and: [ (needs at: each) includes: name ] ]
]

{ #category : 'accessing' }
BrkCatalog >> projects [

	^ projects
]

{ #category : 'ordering' }
BrkCatalog >> reachedFrom: aName in: aDictionary [
	"Two projects can need each other."

	| reached waiting |
	reached := Set new.
	waiting := OrderedCollection with: aName.
	[ waiting isEmpty ] whileFalse: [
		(aDictionary at: waiting removeFirst ifAbsent: [ #(  ) ]) do: [ :each |
			(reached includes: each) ifFalse: [
				reached add: each.
				waiting add: each ] ] ].
	^ reached
]

{ #category : 'ordering' }
BrkCatalog >> readNeeds [
	"For each name, all the names that it needs, near or far."

	| direct |
	direct := (projects collect: [ :each | each name asLowercase -> each askedNames ]) asDictionary.
	needs := direct keys collect: [ :each | each -> (self reachedFrom: each in: direct) ] as: Dictionary
]

{ #category : 'private' }
BrkCatalog >> releaseFor: aRepair of: aProject in: aDictionary [
	"A repair without a repository is about the project itself, which no baseline asked for."

	^ aRepair repository
		  ifEmpty: [ aDictionary at: aProject label ifAbsentPut: [ BrkReadyRelease of: aProject name at: aProject version ] ]
		  ifNotEmpty: [ aDictionary at: aRepair place ifAbsentPut: [ BrkReadyRelease of: aRepair repository at: aRepair version ] ]
]

{ #category : 'accessing' }
BrkCatalog >> releases [
	"What to publish, the most useful first. A repair that nobody could try comes with the others: the repository must change in any case."

	| releases |
	releases := Dictionary new.
	projects do: [ :project |
		project faults do: [ :fault |
			fault repairs do: [ :each | (self releaseFor: each of: project in: releases) add: each for: fault of: project ] ] ].
	^ releases values asArray sorted: [ :one :other | one isBefore: other ]
]

{ #category : 'running' }
BrkCatalog >> runWith: aCheck [
	"Check them all, those that others need first. My projects change their order, so the check gets them again."

	aCheck prepareImagesFor: projects.
	aCheck read: projects.
	self sortByNeed.
	aCheck resolve: projects
]

{ #category : 'initialization' }
BrkCatalog >> setProjects: aCollection leftOut: addresses [
	"One of each name. GitHub does not tell small letters from capital ones."

	| names |
	names := Set new.
	projects := (aCollection reject: [ :each |
		             | name isKnown |
		             name := each name asLowercase.
		             isKnown := names includes: name.
		             names add: name.
		             isKnown ]) asArray.
	leftOut := addresses.
	needs := Dictionary new
]

{ #category : 'ordering' }
BrkCatalog >> sortByNeed [

	| counts |
	self readNeeds.
	counts := (projects collect: [ :each | each -> (self needersOf: each) ]) asDictionary.
	projects := projects sorted: [ :one :other |
		            (counts at: one) = (counts at: other)
			            ifTrue: [ one name asLowercase <= other name asLowercase ]
			            ifFalse: [ (counts at: one) > (counts at: other) ] ]
]
