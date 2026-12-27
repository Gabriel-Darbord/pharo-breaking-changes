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

	PltDoorStuck signal: 'stuck'
]

{ #category : 'moving' }
PltDoor >> open [

	PltDoorError signal: 'locked'
]
