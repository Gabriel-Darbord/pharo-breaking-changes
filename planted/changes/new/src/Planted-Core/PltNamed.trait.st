"
I give a name to an object.
"
Trait {
	#name : 'PltNamed',
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'naming' }
PltNamed >> shortName [

	^ self class name allButFirst: 3
]
