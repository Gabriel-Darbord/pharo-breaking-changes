"
I write another repository description in a baseline: one that names a version.

	BrkLineRepair in: 'github://o/a' at: 'v1.0.0' from: 'github://o/b:main' to: 'github://o/b:v2.1.0'
"
Class {
	#name : 'BrkLineRepair',
	#superclass : 'BrkRepair',
	#instVars : [
		'from',
		'to'
	],
	#category : 'BreakingChanges-Resolver',
	#package : 'BreakingChanges-Resolver'
}

{ #category : 'instance creation' }
BrkLineRepair class >> in: aRepository at: aVersion from: aDescription to: anotherDescription [

	^ self new
		  setRepository: aRepository version: aVersion;
		  setFrom: aDescription to: anotherDescription;
		  yourself
]

{ #category : 'trying' }
BrkLineRepair >> amend: aBaselineDefinitions of: aRepository at: aVersion [
	"Most baselines write the whole address. The others put it together from pieces."

	| definitions |
	(aRepository = repository and: [ aVersion printString = version ]) ifFalse: [ ^ aBaselineDefinitions ].
	definitions := aBaselineDefinitions definitions.
	definitions := (definitions anySatisfy: [ :each | self isWrittenIn: each ])
		               ifTrue: [
			               definitions collect: [ :each |
				               (self isWrittenIn: each)
					               ifTrue: [
					               self definition: each withSource: (each source copyReplaceAll: from printString with: to printString) ]
					               ifFalse: [ each ] ] ]
		               ifFalse: [ definitions collect: [ :each | self amendComputedIn: each ] ].
	^ aBaselineDefinitions class definitions: definitions repository: aBaselineDefinitions repositoryDescription
]

{ #category : 'private' }
BrkLineRepair >> amendComputedIn: aDefinition [
	"What is computed for `repository:` becomes the other address when it is the wrong one. From the last place to the first, so that the others do not move."

	| source places |
	(aDefinition isMethodDefinition and: [ aDefinition source includesSubstring: 'repository:' ]) ifFalse: [ ^ aDefinition ].
	source := aDefinition source.
	places := (OCParser parseFaultyMethod: source) allChildren
		          select: [ :each |
		          each isMessage and: [ each selector = #repository: and: [ each arguments first isLiteralNode not ] ] ]
		          thenCollect: [ :each | each arguments first ].
	places ifEmpty: [ ^ aDefinition ].
	(places asArray sorted: [ :one :other | one start > other start ]) do: [ :each |
		source := source copyReplaceFrom: each start to: each stop with: (self computed: (source copyFrom: each start to: each stop)) ].
	^ self definition: aDefinition withSource: source
]

{ #category : 'converting' }
BrkLineRepair >> asJSON [

	^ super asJSON
		  at: 'from' put: from;
		  at: 'to' put: to;
		  yourself
]

{ #category : 'private' }
BrkLineRepair >> computed: aString [

	^ String streamContents: [ :stream |
		  stream
			  nextPutAll: '((';
			  nextPutAll: aString;
			  nextPutAll: ') in: [ :address | address = ';
			  print: from;
			  nextPutAll: ' ifTrue: [ ';
			  print: to;
			  nextPutAll: ' ] ifFalse: [ address ] ])' ]
]

{ #category : 'private' }
BrkLineRepair >> definition: aDefinition withSource: aString [

	^ MCMethodDefinition
		  className: aDefinition className
		  classIsMeta: aDefinition classIsMeta
		  selector: aDefinition selector
		  category: aDefinition category
		  timeStamp: ''
		  source: aString
]

{ #category : 'accessing' }
BrkLineRepair >> from [
	"What the baseline has now."

	^ from
]

{ #category : 'private' }
BrkLineRepair >> isWrittenIn: aDefinition [
	"The quotes keep `github://o/b` apart from `github://o/b:main`."

	^ aDefinition isMethodDefinition and: [ aDefinition source includesSubstring: from printString ]
]

{ #category : 'initialization' }
BrkLineRepair >> setFrom: aDescription to: anotherDescription [

	from := aDescription.
	to := anotherDescription
]

{ #category : 'accessing' }
BrkLineRepair >> text [

	^ 'Write `{1}` instead of `{2}`.' format: {
		  to.
		  from }
]

{ #category : 'accessing' }
BrkLineRepair >> to [

	^ to
]

{ #category : 'testing' }
BrkLineRepair >> wrote: aDescription in: aRepository at: aVersionName [

	^ to = aDescription and: [ repository = aRepository and: [ version = aVersionName ] ]
]
