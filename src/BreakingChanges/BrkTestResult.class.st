"
I am how one test ended in one image. My cause is the break that explains a failure, or nil: then the project answers, but not as before.

	(BrkTestResult from: { 'test' -> 'CounterTest>>#testAdd'. 'outcome' -> 'passed' } asDictionary) passed
"
Class {
	#name : 'BrkTestResult',
	#superclass : 'Object',
	#instVars : [
		'name',
		'outcome',
		'exception',
		'message',
		'receiver',
		'selector',
		'stack',
		'cause'
	],
	#category : 'BreakingChanges-Behaviour',
	#package : 'BreakingChanges',
	#tag : 'Behaviour'
}

{ #category : 'instance creation' }
BrkTestResult class >> from: aDictionary [

	^ self new setDictionary: aDictionary
]

{ #category : 'converting' }
BrkTestResult >> asJSON [

	^ OrderedDictionary new
		  at: 'test' put: name;
		  at: 'message' put: self message;
		  at: 'cause' put: (cause ifNotNil: [ cause subject ]);
		  yourself
]

{ #category : 'accessing' }
BrkTestResult >> cause [

	^ cause
]

{ #category : 'accessing' }
BrkTestResult >> cause: aBreak [

	cause := aBreak
]

{ #category : 'testing' }
BrkTestResult >> failed [

	^ #( 'failure' 'error' 'crash' 'missing' ) includes: outcome
]

{ #category : 'testing' }
BrkTestResult >> isExplained [

	^ cause isNotNil
]

{ #category : 'accessing' }
BrkTestResult >> message [

	^ exception isEmpty
		  ifTrue: [ message ]
		  ifFalse: [
				  '{1}: {2}' format: {
						  exception.
						  message } ]
]

{ #category : 'accessing' }
BrkTestResult >> name [

	^ name
]

{ #category : 'accessing' }
BrkTestResult >> outcome [

	^ outcome
]

{ #category : 'testing' }
BrkTestResult >> passed [

	^ outcome = 'passed'
]

{ #category : 'printing' }
BrkTestResult >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: name;
		space;
		nextPutAll: outcome;
		space;
		nextPutAll: self message;
		nextPut: $)
]

{ #category : 'accessing' }
BrkTestResult >> receiver [
	"The name of the class that did not understand a message, or nil."

	^ receiver
]

{ #category : 'accessing' }
BrkTestResult >> selector [

	^ selector
]

{ #category : 'initialization' }
BrkTestResult >> setDictionary: aDictionary [

	name := aDictionary at: 'test'.
	outcome := aDictionary at: 'outcome'.
	exception := aDictionary at: 'exception' ifAbsent: [ '' ].
	message := aDictionary at: 'message' ifAbsent: [ '' ].
	receiver := aDictionary at: 'receiver' ifAbsent: [ nil ].
	selector := aDictionary at: 'selector' ifAbsent: [ nil ].
	stack := (aDictionary at: 'stack' ifAbsent: [ #(  ) ]) collect: [ :each | BrkCall from: each ]
]

{ #category : 'accessing' }
BrkTestResult >> stack [
	"The calls that led to the error, the innermost first."

	^ stack
]
