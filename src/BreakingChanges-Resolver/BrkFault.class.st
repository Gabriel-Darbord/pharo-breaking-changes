"
I am one error of the resolver, with its cause and its repairs. One error can need two repairs in two repositories: the first version of one, and the line of the other that names this version.

My places are lines of baselines, the cause first. Each one is a dictionary:
- `repository`, `version` and `project` name the baseline;
- `read` is the version or the branch where it was read, which a repair can change;
- `texts` says how to find the line, the best way first. Each way is an array of texts that the line has;
- `does` says what the line does.

	(BrkFault kind: #unversionedReference text: 'github://o/b:main names no version')
		chain: 'a v1.0.0';
		repair: repair
"
Class {
	#name : 'BrkFault',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'text',
		'places',
		'chain',
		'note',
		'repairs'
	],
	#category : 'BreakingChanges-Resolver',
	#package : 'BreakingChanges-Resolver'
}

{ #category : 'instance creation' }
BrkFault class >> kind: aSymbol text: aString [

	^ self new setKind: aSymbol text: aString
]

{ #category : 'accessing' }
BrkFault >> addPlace: aDictionary [

	places add: aDictionary
]

{ #category : 'converting' }
BrkFault >> asJSON [

	^ OrderedDictionary new
		  at: 'kind' put: kind asString;
		  at: 'text' put: text;
		  at: 'chain' put: chain;
		  at: 'note' put: note;
		  at: 'places' put: places asArray;
		  at: 'repairs' put: (repairs collect: [ :each | each asJSON ] as: Array);
		  yourself
]

{ #category : 'accessing' }
BrkFault >> chain: aString [
	"The versions from the root to the one that has the fault, or nil when the caller asked for it."

	chain := aString
]

{ #category : 'accessing' }
BrkFault >> keepRepairs: aBlock [

	repairs := repairs select: aBlock
]

{ #category : 'accessing' }
BrkFault >> key [
	"Two errors at the same place are one fault, also when a repair changed what the resolver says about it."

	| place texts |
	places ifEmpty: [ ^ text ].
	place := places first.
	texts := place at: 'texts'.
	^ ' ' join: {
		  (place at: 'repository').
		  (place at: 'version').
		  (place at: 'project') } , (texts ifEmpty: [ { kind } ] ifNotEmpty: [ texts first ])
]

{ #category : 'accessing' }
BrkFault >> kind [

	^ kind
]

{ #category : 'accessing' }
BrkFault >> note: aString [

	note := aString
]

{ #category : 'accessing' }
BrkFault >> places [

	^ places
]

{ #category : 'printing' }
BrkFault >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: kind;
		nextPutAll: ' ';
		nextPutAll: text;
		nextPut: $)
]

{ #category : 'accessing' }
BrkFault >> repair: aRepair [
	"It takes the place of one that changes the same thing in another way. Answer whether there is something new to try."

	(repairs includes: aRepair) ifTrue: [ ^ false ].
	repairs := repairs reject: [ :each | each changesSameAs: aRepair ].
	repairs add: aRepair.
	^ aRepair canBeTried
]

{ #category : 'accessing' }
BrkFault >> repairs [

	^ repairs
]

{ #category : 'initialization' }
BrkFault >> setKind: aSymbol text: aString [

	kind := aSymbol.
	text := aString.
	places := OrderedCollection new.
	repairs := OrderedCollection new
]

{ #category : 'accessing' }
BrkFault >> text [

	^ text
]
