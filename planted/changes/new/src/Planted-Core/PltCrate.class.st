"
My name was `PltBox`.
"
Class {
	#name : 'PltCrate',
	#superclass : 'Object',
	#instVars : [
		'content'
	],
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'accessing' }
PltCrate >> content [

	^ content
]

{ #category : 'accessing' }
PltCrate >> content: anObject [

	content := anObject
]

{ #category : 'accessing' }
PltCrate >> isFull [

	^ content isNotNil and: [ content ~= 0 ]
]

{ #category : 'accessing' }
PltCrate >> swapWith: anObject [

	| before |
	before := content.
	content := anObject.
	^ before
]
