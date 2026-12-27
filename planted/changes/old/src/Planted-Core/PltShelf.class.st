"
I hold three books, and give them to blocks.
"
Class {
	#name : 'PltShelf',
	#superclass : 'Object',
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'instance creation' }
PltShelf class >> standard [

	^ self new
]

{ #category : 'enumerating' }
PltShelf >> books [

	^ #( 3 1 2 )
]

{ #category : 'enumerating' }
PltShelf >> booksCollect: aBlock [

	^ self books collect: [ :each | aBlock value: each ]
]

{ #category : 'enumerating' }
PltShelf >> booksDo: aBlock [

	self books do: [ :each | aBlock value: each ]
]
