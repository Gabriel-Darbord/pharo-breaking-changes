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

	^ PltTallShelf new
]

{ #category : 'enumerating' }
PltShelf >> books [

	^ #( 3 1 2 )
]

{ #category : 'enumerating' }
PltShelf >> booksCollect: aBlock [

	^ self books withIndexCollect: [ :each :index | aBlock cull: each cull: index ]
]

{ #category : 'enumerating' }
PltShelf >> booksDo: aBlock [

	self books doWithIndex: [ :each :index | aBlock value: each value: index ]
]
