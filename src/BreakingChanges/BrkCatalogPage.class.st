"
I am the report about all the projects of a catalog. I begin with the repairs, those that help the most projects first.

I have the day and not the hour, and every list has an order, so two runs on the same day give the same text.

	(BrkCatalogPage for: catalog)
		source: 'projects.txt';
		pharo: '15.0.0';
		contents
"
Class {
	#name : 'BrkCatalogPage',
	#superclass : 'BrkReadyPage',
	#instVars : [
		'catalog',
		'source',
		'pharo',
		'date'
	],
	#category : 'BreakingChanges-Ready',
	#package : 'BreakingChanges',
	#tag : 'Ready'
}

{ #category : 'instance creation' }
BrkCatalogPage class >> for: aCatalog [

	^ self new setCatalog: aCatalog
]

{ #category : 'writing' }
BrkCatalogPage >> byName: projects [

	^ projects sorted: [ :one :other | one label asLowercase <= other label asLowercase ]
]

{ #category : 'accessing' }
BrkCatalogPage >> date: aDate [

	date := aDate
]

{ #category : 'accessing' }
BrkCatalogPage >> fileName [

	^ 'ready.md'
]

{ #category : 'writing' }
BrkCatalogPage >> namesOf: projects [

	^ ', ' join: (projects collect: [ :each | catalog nameOf: each ])
]

{ #category : 'writing' }
BrkCatalogPage >> needOf: aRelease [
	"Who waits for it, and for whom it is enough."

	| projects others |
	projects := aRelease projects.
	others := aRelease projectsWithNoOther.
	^ String streamContents: [ :aStream |
		  aStream
			  nextPutAll: (self linkTo: aRelease repository);
			  nextPutAll: ' stops ';
			  nextPutAll: (self plural: projects size of: 'project');
			  nextPutAll: ': ';
			  nextPutAll: (self namesOf: projects);
			  nextPut: $..
		  others ifNotEmpty: [
			  aStream
				  nextPutAll: ' This is enough for ';
				  nextPutAll: (others size = projects size
					   ifTrue: [
						   projects size = 1
							   ifTrue: [ 'it' ]
							   ifFalse: [ 'all of them' ] ]
					   ifFalse: [ self namesOf: others ]);
				  nextPut: $. ] ]
]

{ #category : 'accessing' }
BrkCatalogPage >> pharo: aString [
	"The version of the Pharo that resolved the projects."

	pharo := aString
]

{ #category : 'initialization' }
BrkCatalogPage >> setCatalog: aCatalog [

	catalog := aCatalog.
	date := Date today
]

{ #category : 'accessing' }
BrkCatalogPage >> source: aString [
	"The file or the address of the list."

	source := aString
]

{ #category : 'writing' }
BrkCatalogPage >> states [
	"What each state means for a reader, the best one first."

	^ {
		  (#ready -> 'ready: it resolves as it is').
		  (#repairable -> 'it resolves once the repairs are made').
		  (#undecided -> 'a person must decide about a repair').
		  (#unknown -> 'the check could not be done').
		  (#unversioned -> 'it has no version') }
]

{ #category : 'writing' }
BrkCatalogPage >> writeChange: aChange [

	self line: ('- {1}{2}' format: {
		 (aChange isTried
			  ifTrue: [ '' ]
			  ifFalse: [ '*To decide:* ' ]).
		 aChange text }).
	aChange isTried ifFalse: [
		aChange reasons do: [ :each | self line: ('  - The resolver says: {1}.' format: { (' ' join: each lines) }) ] ].
	self writeLines: aChange lines indent: 2.
	aChange notes do: [ :each | self line: '  - ' , each ]
]

{ #category : 'writing' }
BrkCatalogPage >> writeContents [

	self title: 'Which projects are ready for the new version selection?' level: 1.
	self line: ('This is the answer of `breaking-changes ready --catalog {1}`, of {2},' format: {
		 source.
		 date yyyymmdd }).
	self line: ('with `{1}`. It checks the newest version of each project, unless the list names another one.' format: { pharo }).
	self line: ''.
	self writeStates.
	self writeReleases.
	self writeHeldByPharo.
	self writeUnknown.
	self writeProjects.
	self writeUnversioned
]

{ #category : 'writing' }
BrkCatalogPage >> writeHeldByPharo [

	| held |
	held := catalog heldByPharo.
	held ifEmpty: [ ^ self ].
	self title: 'What Pharo itself holds' level: 2.
	self line: 'This Pharo already has these projects, but at no version. The new version selection'.
	self line: 'then refuses to load a version of them. Their repairs are in Pharo, so the answers above'.
	self line: 'do not count them.'.
	self line: ''.
	held do: [ :each |
		self line: ('- {1}, from {2}: needed by {3}.' format: {
			 each key first.
			 (self quoted: each key second).
			 (self plural: each value size of: 'project') }) ]
]

{ #category : 'writing' }
BrkCatalogPage >> writeProjects [

	| meanings |
	meanings := self states asDictionary.
	self title: 'All that have a version' level: 2.
	self line: 'The ones that the most projects of the list need come first.'.
	self line: ''.
	self line: '| Project | Version | Needed by | Answer |'.
	self line: '| --- | --- | --- | --- |'.
	catalog projects do: [ :each |
		each version ifNotNil: [ :version |
			self line: ('| {1} | {2} | {3} | {4} |' format: {
				 (self linkTo: each name).
				 version.
				 (catalog needersOf: each).
				 (meanings at: each state) }) ] ]
]

{ #category : 'writing' }
BrkCatalogPage >> writeRelease: aRelease [

	self title: aRelease label level: 3.
	self line: (self needOf: aRelease).
	self line: ''.
	aRelease changes do: [ :each | self writeChange: each ]
]

{ #category : 'writing' }
BrkCatalogPage >> writeReleases [

	| releases |
	releases := catalog releases.
	releases ifEmpty: [ ^ self ].
	self title: 'The repairs' level: 2.
	self line: 'One new version of a repository can bring all that its part says. The first ones help the'.
	self line: 'most projects. A repair *to decide* was not tried: a person must choose it.'.
	releases do: [ :each | self writeRelease: each ]
]

{ #category : 'writing' }
BrkCatalogPage >> writeStates [

	self line: '| Answer | Projects |'.
	self line: '| --- | --- |'.
	self states do: [ :each |
		self line: ('| {1} | {2} |' format: {
			 each value.
			 (catalog in: each key) size }) ]
]

{ #category : 'writing' }
BrkCatalogPage >> writeUnknown [

	| unknown |
	unknown := catalog in: #unknown.
	(unknown isEmpty and: [ catalog leftOut isEmpty ]) ifTrue: [ ^ self ].
	self title: 'Not checked' level: 2.
	(self byName: unknown) do: [ :each |
		self line: ('- {1}: {2}' format: {
			 (self linkTo: each name).
			 ((each problem ifNil: [ '' ]) lines at: 1 ifAbsent: [ 'there is no answer' ]) }) ].
	catalog leftOut sorted do: [ :each | self line: ('- {1}: it is not on GitHub.' format: { each }) ]
]

{ #category : 'writing' }
BrkCatalogPage >> writeUnversioned [

	| unversioned |
	unversioned := catalog in: #unversioned.
	unversioned ifEmpty: [ ^ self ].
	self title: 'Without a version' level: 2.
	self line: 'No baseline can ask for these projects before they publish a first version.'.
	self line: ''.
	(self byName: unversioned) do: [ :each | self line: '- ' , (self linkTo: each name) ]
]
