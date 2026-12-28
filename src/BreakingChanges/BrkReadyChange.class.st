"
I am one thing to change in a version of a repository, with the lines of all the faults that ask for it. Several projects of a catalog can have the same fault.
"
Class {
	#name : 'BrkReadyChange',
	#superclass : 'Object',
	#instVars : [
		'text',
		'isTried',
		'lines',
		'notes'
	],
	#category : 'BreakingChanges-Ready',
	#package : 'BreakingChanges',
	#tag : 'Ready'
}

{ #category : 'instance creation' }
BrkReadyChange class >> for: aRepair [

	^ self new setText: aRepair text isTried: aRepair isTried
]

{ #category : 'adding' }
BrkReadyChange >> addFault: aFault [

	aFault lines do: [ :each | lines at: each url put: each ].
	aFault note ifNotNil: [ :note | notes add: note ]
]

{ #category : 'testing' }
BrkReadyChange >> isTried [

	^ isTried
]

{ #category : 'accessing' }
BrkReadyChange >> lines [

	^ (lines associations sorted: [ :one :other | one key <= other key ]) collect: [ :each | each value ]
]

{ #category : 'accessing' }
BrkReadyChange >> notes [

	^ notes asArray sorted
]

{ #category : 'initialization' }
BrkReadyChange >> setText: aString isTried: aBoolean [

	text := aString.
	isTried := aBoolean.
	lines := Dictionary new.
	notes := Set new
]

{ #category : 'accessing' }
BrkReadyChange >> text [

	^ text
]
