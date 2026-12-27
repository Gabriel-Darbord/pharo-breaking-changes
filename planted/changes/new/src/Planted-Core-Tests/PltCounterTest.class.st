"
I am a test of the old version.
"
Class {
	#name : 'PltCounterTest',
	#superclass : 'TestCase',
	#category : 'Planted-Core-Tests',
	#package : 'Planted-Core-Tests'
}

{ #category : 'tests' }
PltCounterTest >> testBeZero [

	self
		assert: (PltCounter new
				 increase;
				 beZero;
				 value)
		equals: 0
]

{ #category : 'tests' }
PltCounterTest >> testDouble [

	self
		assert: (PltCounter new
				 jumpTo: 2;
				 double)
		equals: 5
]

{ #category : 'tests' }
PltCounterTest >> testIncrease [

	self
		assert: (PltCounter new
				 increase;
				 value)
		equals: 1
]

{ #category : 'tests' }
PltCounterTest >> testTriple [

	self
		assert: (PltCounter new
				 jumpTo: 2;
				 triple)
		equals: 6
]
