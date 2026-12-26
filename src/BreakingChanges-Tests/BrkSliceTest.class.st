"
I test how the statements that one message needs are cut out of a longer method.
"
Class {
	#name : 'BrkSliceTest',
	#superclass : 'TestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'private' }
BrkSliceTest >> assert: aSelector in: aSource givesCode: aString [

	self assert: (self sliceOf: aSelector in: aSource) code equals: aString withUnixLineEndings
]

{ #category : 'private' }
BrkSliceTest >> sliceOf: aSelector in: aSource [

	| method |
	method := BrkMethod class: #CounterTest source: aSource protocol: 'tests'.
	^ BrkSlice of: (method messages detect: [ :each | each selector = aSelector ]) in: method ast body statements
]

{ #category : 'tests' }
BrkSliceTest >> testExpectedException [

	self
		assert: ((self sliceOf: #fail in: 'testFail | counter | counter := Counter new. self should: [ counter fail ] raise: Error')
				 codeHandling: #Error)
		equals: '| counter |
counter := Counter new.
self assert: ([ counter fail. false ] on: Error do: [ :error | error return: true ])' withUnixLineEndings
]

{ #category : 'tests' }
BrkSliceTest >> testKeepsTheStatementsThatMakeItsVariables [

	self
		assert: #add:
		in: 'testAdd | counter other | other := 4. counter := Counter new. counter reset. counter add: 3'
		givesCode: '| counter |
counter := Counter new.
counter reset.
counter add: 3'
]

{ #category : 'tests' }
BrkSliceTest >> testTakesTheExpressionOutOfTheAssertion [

	self assert: #add: in: 'testAdd self assert: (Counter new add: 3) equals: 3' givesCode: 'Counter new add: 3'
]

{ #category : 'tests' }
BrkSliceTest >> testVariableFromNowhereHasNoCode [

	self assert: (self sliceOf: #add: in: 'testAdd counter add: 3') code isNil
]

{ #category : 'tests' }
BrkSliceTest >> testVariableFromTheTestHasNoCode [

	self assert: (self sliceOf: #add: in: 'testAdd | counter | counter := self newCounter. counter add: 3') code isNil
]
