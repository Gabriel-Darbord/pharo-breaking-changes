"
I change my trait as `PltBadge` does, and write both methods myself.
"
Class {
	#name : 'PltPoster',
	#superclass : 'Object',
	#traits : 'PltTitled - {#subtitle}',
	#classTraits : 'PltTitled classTrait',
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'naming' }
PltPoster >> heading [

	^ self title
]

{ #category : 'naming' }
PltPoster >> subtitle [

	^ 'Subtitle of a poster'
]
