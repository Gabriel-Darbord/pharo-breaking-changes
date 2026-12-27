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
PltCounterTest >> testAsCounter [

	self assert: 5 asPltCounter value equals: 5
]

{ #category : 'tests' }
PltCounterTest >> testClear [

	self
		assert: (PltCounter new
				 increase;
				 clear;
				 value)
		equals: 0
]

{ #category : 'tests' }
PltCounterTest >> testDouble [

	self
		assert: (PltCounter new
				 jumpTo: 2;
				 double)
		equals: 4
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
PltCounterTest >> testStartingAt [

	self assert: (PltCounter startingAt: 3) value equals: 3
]

{ #category : 'tests' }
PltCounterTest >> testTriple [

	self
		assert: (PltCounter new
				 jumpTo: 2;
				 triple)
		equals: 6
]
