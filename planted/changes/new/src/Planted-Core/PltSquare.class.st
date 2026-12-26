"
I am a shape.
"
Class {
	#name : 'PltSquare',
	#superclass : 'PltShape',
	#instVars : [
		'side'
	],
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'accessing' }
PltSquare >> area [

	^ side * side
]

{ #category : 'accessing' }
PltSquare >> corners [

	^ 4
]

{ #category : 'accessing' }
PltSquare >> perimeter [

	^ side * 4
]

{ #category : 'accessing' }
PltSquare >> side: aNumber [

	side := aNumber
]

{ #category : 'accessing' }
PltSquare >> title [

	^ 'square'
]
