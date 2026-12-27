"
I am no longer a collection in the new version.
"
Class {
	#name : 'PltQueue',
	#superclass : 'Object',
	#instVars : [
		'items'
	],
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'accessing' }
PltQueue >> next [

	^ items removeFirst
]
