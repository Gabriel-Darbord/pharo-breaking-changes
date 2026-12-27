"
I am a test of the old version.
"
Class {
	#name : 'PltHeapTest',
	#superclass : 'TestCase',
	#category : 'Planted-Core-Tests',
	#package : 'Planted-Core-Tests'
}

{ #category : 'tests' }
PltHeapTest >> testDo [

	| sum |
	sum := 0.
	PltHeap new do: [ :each | sum := sum + each ].
	self assert: sum equals: 6
]
