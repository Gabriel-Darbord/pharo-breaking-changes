"
A method gives another number of values to a block of the user. A block that takes one argument fails when it gets two.
"
Class {
	#name : 'BrkBlockArgumentsChanged',
	#superclass : 'BrkMethodBreak',
	#instVars : [
		'argumentIndex',
		'oldCount',
		'newCount'
	],
	#category : 'BreakingChanges-Breaks',
	#package : 'BreakingChanges',
	#tag : 'Breaks'
}

{ #category : 'proofs' }
BrkBlockArgumentsChanged >> acceptsMessage: aString [

	^ aString includesSubstring: 'argument'
]

{ #category : 'initialization' }
BrkBlockArgumentsChanged >> argument: anIndex from: anOldCount to: aNewCount [

	argumentIndex := anIndex.
	oldCount := anOldCount.
	newCount := aNewCount
]

{ #category : 'explaining' }
BrkBlockArgumentsChanged >> explains: aTestResult [

	^ (self acceptsMessage: aTestResult message) and: [ self isIn: aTestResult stack ]
]

{ #category : 'accessing' }
BrkBlockArgumentsChanged >> kind [

	^ 'block-arguments-changed'
]

{ #category : 'accessing' }
BrkBlockArgumentsChanged >> sentence [

	^ '`{1}` now gives {2} to its block `{3}`, and gave {4}' format: {
			  method name.
			  (self textOf: newCount).
			  (method ast argumentNames at: argumentIndex).
			  oldCount }
]

{ #category : 'private' }
BrkBlockArgumentsChanged >> textOf: aCount [

	^ aCount = 1
		  ifTrue: [ '1 value' ]
		  ifFalse: [ '{1} values' format: { aCount } ]
]
