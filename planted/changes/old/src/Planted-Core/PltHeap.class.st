"
Pharo has all my methods too. But my superclass only asks its subclasses to write `do:`.
"
Class {
	#name : 'PltHeap',
	#superclass : 'Collection',
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'enumerating' }
PltHeap >> do: aBlock [

	#( 3 1 2 ) do: aBlock
]

{ #category : 'enumerating' }
PltHeap >> isEmpty [

	^ false
]
