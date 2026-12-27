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

{ #category : 'accessing' }
PltNumberHolder >> value [

	^ value ifNil: [ value := 0 ]
]
