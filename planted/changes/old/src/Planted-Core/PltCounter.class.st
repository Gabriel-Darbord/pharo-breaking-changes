"
I count. Many of my methods change.

	PltCounter new increase; value
"
Class {
	#name : 'PltCounter',
	#superclass : 'PltNumberHolder',
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'instance creation' }
PltCounter class >> startingAt: aNumber [

	^ self new
		  initializeAt: aNumber;
		  yourself
]

{ #category : 'instance creation' }
PltCounter class >> zero [

	^ self new
]

{ #category : 'counting' }
PltCounter >> addOne [

	value := self value + 1.
	^ value
]

{ #category : 'counting' }
PltCounter >> clear [

	value := 0
]

{ #category : 'counting' }
PltCounter >> double [

	value := self value * 2.
	^ value
]

{ #category : 'private' }
PltCounter >> forget [

	value := nil
]

{ #category : 'counting' }
PltCounter >> increase [

	value := self value + 1
]

{ #category : 'initialization' }
PltCounter >> initializeAt: aNumber [

	value := aNumber
]

{ #category : 'counting' }
PltCounter >> jumpTo: aNumber [

	value := aNumber.
	^ value
]

{ #category : 'printing' }
PltCounter >> printOn: aStream [

	aStream
		nextPutAll: 'a counter at ';
		print: self value
]

{ #category : 'counting' }
PltCounter >> reset [

	value := 0.
	^ nil
]

{ #category : 'counting' }
PltCounter >> triple [

	value := self value * 3.
	^ value
]
