"
I say whether a user may count on something, and why.

	(BrkVisibility internal: 'it is in a private protocol') isPublic ""false""
"
Class {
	#name : 'BrkVisibility',
	#superclass : 'Object',
	#instVars : [
		'isPublic',
		'reason'
	],
	#category : 'BreakingChanges-Visibility',
	#package : 'BreakingChanges',
	#tag : 'Visibility'
}

{ #category : 'instance creation' }
BrkVisibility class >> internal: aReason [

	^ self new setPublic: false reason: aReason
]

{ #category : 'instance creation' }
BrkVisibility class >> public: aReason [

	^ self new setPublic: true reason: aReason
]

{ #category : 'testing' }
BrkVisibility >> isPublic [

	^ isPublic
]

{ #category : 'printing' }
BrkVisibility >> printOn: aStream [

	aStream
		nextPutAll: (isPublic
				 ifTrue: [ 'public' ]
				 ifFalse: [ 'internal' ]);
		nextPutAll: ' because ';
		nextPutAll: reason
]

{ #category : 'accessing' }
BrkVisibility >> reason [
	"The end of a sentence that begins with 'public because' or 'internal because'."

	^ reason
]

{ #category : 'initialization' }
BrkVisibility >> setPublic: aBoolean reason: aString [

	isPublic := aBoolean.
	reason := aString
]
