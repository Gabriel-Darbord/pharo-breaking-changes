"
I am abstract: a user writes subclasses of me.
"
Class {
	#name : 'PltShape',
	#superclass : 'Object',
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'accessing' }
PltShape >> area [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
PltShape >> corners [

	^ 0
]

{ #category : 'accessing' }
PltShape >> title [

	^ self subclassResponsibility
]
