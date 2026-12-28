"
I am one reason why a project does not resolve, as the worker answered it, with the lines of the baselines that cause it. The first line is the cause.

	(BrkReadyFault from: dictionary clones: 'clones' asFileReference) lines
"
Class {
	#name : 'BrkReadyFault',
	#superclass : 'Object',
	#instVars : [
		'facts',
		'lines',
		'repairs'
	],
	#category : 'BreakingChanges-Ready',
	#package : 'BreakingChanges',
	#tag : 'Ready'
}

{ #category : 'instance creation' }
BrkReadyFault class >> from: aDictionary clones: aFolder [
	"The worker says where to look, and the clones have the files."

	^ self from: aDictionary lines: ((aDictionary at: 'places') flatCollect: [ :each | BrkBaselineLine for: each in: aFolder ])
]

{ #category : 'instance creation' }
BrkReadyFault class >> from: aDictionary lines: aCollection [

	^ self new setFacts: aDictionary lines: aCollection
]

{ #category : 'converting' }
BrkReadyFault >> asJSON [

	^ OrderedDictionary new
		  at: 'kind' put: self kind;
		  at: 'text' put: self text;
		  at: 'chain' put: self chain;
		  at: 'note' put: self note;
		  at: 'left' put: self isLeft;
		  at: 'lines' put: (lines collect: [ :each | each asJSON ]);
		  at: 'repairs' put: (repairs collect: [ :each | each asJSON ]);
		  yourself
]

{ #category : 'accessing' }
BrkReadyFault >> chain [
	"The versions from the project to the one that has the fault, or nil."

	^ facts at: 'chain'
]

{ #category : 'testing' }
BrkReadyFault >> isLeft [
	"Whether it is still there after the repairs."

	^ facts at: 'left'
]

{ #category : 'accessing' }
BrkReadyFault >> kind [
	"The name that the resolver gives to this kind of error."

	^ facts at: 'kind'
]

{ #category : 'accessing' }
BrkReadyFault >> lines [

	^ lines
]

{ #category : 'accessing' }
BrkReadyFault >> note [
	"What else a reader must know, or nil."

	^ facts at: 'note'
]

{ #category : 'accessing' }
BrkReadyFault >> repairs [

	^ repairs
]

{ #category : 'initialization' }
BrkReadyFault >> setFacts: aDictionary lines: aCollection [

	facts := aDictionary.
	lines := aCollection asArray.
	repairs := (facts at: 'repairs') collect: [ :each | BrkReadyRepair from: each ]
]

{ #category : 'accessing' }
BrkReadyFault >> text [

	^ facts at: 'text'
]
