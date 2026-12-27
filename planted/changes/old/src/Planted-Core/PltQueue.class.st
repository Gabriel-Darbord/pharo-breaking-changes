"
I am no longer a collection in the new version.
"
Class {
	#name : 'PltQueue',
	#superclass : 'OrderedCollection',
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'accessing' }
PltQueue >> next [

	^ self removeFirst
]
