"
I refuse to move.
"
Class {
	#name : 'PltDoor',
	#superclass : 'Object',
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'moving' }
PltDoor >> close [

	PltDoorError signal: 'stuck'
]

{ #category : 'moving' }
PltDoor >> open [

	PltDoorLocked signal: 'locked'
]
