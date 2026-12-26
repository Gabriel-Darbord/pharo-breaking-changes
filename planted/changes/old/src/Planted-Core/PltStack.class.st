"
I get a superclass between me and the collection.
"
Class {
	#name : 'PltStack',
	#superclass : 'OrderedCollection',
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'accessing' }
PltStack >> top [

	^ self last
]
