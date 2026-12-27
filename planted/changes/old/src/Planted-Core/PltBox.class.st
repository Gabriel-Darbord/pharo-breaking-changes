"
I get the name `PltCrate`, and my old name is gone.
"
Class {
	#name : 'PltBox',
	#superclass : 'Object',
	#instVars : [
		'content'
	],
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'accessing' }
PltBox >> content [

	^ content
]

{ #category : 'accessing' }
PltBox >> content: anObject [

	content := anObject
]

{ #category : 'accessing' }
PltBox >> isFull [

	^ content isNotNil and: [ content ~= 0 ]
]

{ #category : 'accessing' }
PltBox >> swapWith: anObject [

	| before |
	before := content.
	content := anObject.
	^ before
]
