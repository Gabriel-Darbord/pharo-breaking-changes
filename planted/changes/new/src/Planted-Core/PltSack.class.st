"
My name was `PltBag`.
"
Class {
	#name : 'PltSack',
	#superclass : 'Object',
	#instVars : [
		'things'
	],
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'accessing' }
PltSack >> count [

	^ self things size
]

{ #category : 'accessing' }
PltSack >> put: anObject [

	^ self things add: anObject
]

{ #category : 'accessing' }
PltSack >> things [

	^ things ifNil: [ things := OrderedCollection new ]
]
