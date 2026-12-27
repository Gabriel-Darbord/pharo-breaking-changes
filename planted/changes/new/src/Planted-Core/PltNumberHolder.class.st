"
I hold a number.
"
Class {
	#name : 'PltNumberHolder',
	#superclass : 'Object',
	#instVars : [
		'value'
	],
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'instance creation' }
PltNumberHolder class >> zero [

	^ self new
]

{ #category : 'counting' }
PltNumberHolder >> increase [

	value := self value + 1
]

{ #category : 'accessing' }
PltNumberHolder >> value [

	^ value ifNil: [ value := 0 ]
]
