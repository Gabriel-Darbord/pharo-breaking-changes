"
I test the pages of the inspector. No window opens.
"
Class {
	#name : 'BrkInspectorTest',
	#superclass : 'TestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'private' }
BrkInspectorTest >> check [

	^ (BrkPaperCheck
		   old: (BrkVersionBuilder new
				    class: #Counter;
				    version)
		   new: BrkVersionBuilder new version)
		  proveAll;
		  fail: 'CounterTest>>#testAdd' with: 'Got 1 instead of 2.';
		  yourself
]

{ #category : 'tests' }
BrkInspectorTest >> testBehaviour [

	| table |
	table := self check inspectionBehaviour: SpPresenter new.
	self assert: (table items collect: [ :each | each name ] as: Array) equals: #( 'CounterTest>>#testAdd' )
]

{ #category : 'tests' }
BrkInspectorTest >> testBreaks [

	| table |
	table := self check inspectionBreaks: SpPresenter new.
	self assert: table items size equals: 1.
	self
		assert: (table columns collect: [ :each | each evaluation value: table items first ])
		equals: #( 'certain' 'public' 'The class Counter is gone' )
]

{ #category : 'tests' }
BrkInspectorTest >> testProof [

	| break |
	break := self check certainBreaks first.
	self assert: ((break inspectionProof: SpPresenter new) text includesSubstring: 'Counter new use')
]

{ #category : 'tests' }
BrkInspectorTest >> testReport [

	self assert: ((self check inspectionReport: SpPresenter new) text beginsWith: '# From v1.0.0 to v2.0.0')
]
