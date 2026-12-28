"
I am one change that lets a project resolve, as the worker answered it. `repository` is the one to change, and `version` the one with the fault.

When `isTried` is true, the worker did as if I was made, and resolved again. Else a person must decide what to do, and `text` says where to begin.
"
Class {
	#name : 'BrkReadyRepair',
	#superclass : 'Object',
	#instVars : [
		'facts'
	],
	#category : 'BreakingChanges-Ready',
	#package : 'BreakingChanges',
	#tag : 'Ready'
}

{ #category : 'instance creation' }
BrkReadyRepair class >> from: aDictionary [

	^ self new setFacts: aDictionary
]

{ #category : 'converting' }
BrkReadyRepair >> asJSON [

	^ OrderedDictionary new
		  at: 'repository' put: self repository;
		  at: 'version' put: self version;
		  at: 'text' put: self text;
		  at: 'tried' put: self isTried;
		  yourself
]

{ #category : 'testing' }
BrkReadyRepair >> isTried [

	^ facts at: 'tried'
]

{ #category : 'accessing' }
BrkReadyRepair >> place [
	"Two repairs with the same one can be made together."

	^ self version ifNil: [ self repository ] ifNotNil: [ :version | self repository , ' ' , version ]
]

{ #category : 'accessing' }
BrkReadyRepair >> repository [
	"`owner/name`, or an empty text when the caller asked for something wrong."

	| repository |
	repository := facts at: 'repository'.
	^ (repository beginsWith: 'github://')
		  ifTrue: [ repository allButFirst: 'github://' size ]
		  ifFalse: [ repository ]
]

{ #category : 'initialization' }
BrkReadyRepair >> setFacts: aDictionary [

	facts := aDictionary
]

{ #category : 'accessing' }
BrkReadyRepair >> text [

	^ facts at: 'text'
]

{ #category : 'accessing' }
BrkReadyRepair >> version [
	"Nil when the repository has no version."

	^ facts at: 'version'
]
