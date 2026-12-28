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
		'notes',
		'reasons'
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

	reasons add: aFault text.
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

{ #category : 'accessing' }
BrkReadyChange >> reasons [
	"What the resolver says about the faults. A person who must decide needs it, because my text can be the same for many reasons."

	^ reasons asArray sorted
]

{ #category : 'initialization' }
BrkReadyChange >> setText: aString isTried: aBoolean [

	text := aString.
	isTried := aBoolean.
	lines := Dictionary new.
	notes := Set new.
	reasons := Set new
]

{ #category : 'accessing' }
BrkReadyChange >> text [

	^ text
]
