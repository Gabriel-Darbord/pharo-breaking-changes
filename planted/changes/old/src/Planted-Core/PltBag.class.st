"
I get the name `PltSack`, and my old name still works.
"
Class {
	#name : 'PltBag',
	#superclass : 'Object',
	#instVars : [
		'things'
	],
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'accessing' }
PltBag >> count [

	^ self things size
]

{ #category : 'accessing' }
PltBag >> put: anObject [

	^ self things add: anObject
]

{ #category : 'accessing' }
PltBag >> things [

	^ things ifNil: [ things := OrderedCollection new ]
]
