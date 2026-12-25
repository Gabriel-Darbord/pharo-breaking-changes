"
I am a test of the old version.
"
Class {
	#name : 'PltDoorTest',
	#superclass : 'TestCase',
	#category : 'Planted-Core-Tests',
	#package : 'Planted-Core-Tests'
}

{ #category : 'tests' }
PltDoorTest >> testClose [

	self should: [ PltDoor new close ] raise: PltDoorError
]

{ #category : 'tests' }
PltDoorTest >> testOpen [

	self should: [ PltDoor new open ] raise: PltDoorLocked
]
