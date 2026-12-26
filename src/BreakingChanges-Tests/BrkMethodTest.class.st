"
I test what a method tells about itself: the exceptions that it signals, the values that it gives to a block, its deprecation.
"
Class {
	#name : 'BrkMethodTest',
	#superclass : 'TestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'private' }
BrkMethodTest >> method: aSource [

	^ BrkMethod class: #Counter source: aSource protocol: 'accessing'
]

{ #category : 'tests' }
BrkMethodTest >> testBodyForgetsNamesAndComments [

	self
		assert: (self method: 'plus: aNumber "Add." | sum | sum := count + aNumber. ^ sum') body
		equals: (self method: 'add: anInteger | result | result := count + anInteger. ^ result "The sum"') body
]

{ #category : 'tests' }
BrkMethodTest >> testBodyKeepsWhatDiffers [

	self deny: (self method: 'a ^ count + 1') body equals: (self method: 'a ^ count + 2') body.
	self deny: (self method: 'a: x b: y ^ x - y') body equals: (self method: 'a: x b: y ^ y - x') body
]

{ #category : 'tests' }
BrkMethodTest >> testDeprecation [

	self assert: (self method: 'a self deprecated: ''Use b''. ^ self b') isDeprecated.
	self deny: (self method: 'a ^ log deprecated: ''Use b''') isDeprecated.
	self deny: (self method: 'a "self deprecated: no" ^ self b') isDeprecated
]

{ #category : 'tests' }
BrkMethodTest >> testExceptions [

	self assert: (self method: 'a NotFound new object: 3; signal') signalledExceptions equals: #( NotFound ) asSet.
	self assert: (self method: 'a ^ self error: ''No''') signalledExceptions equals: #( Error ) asSet.
	self assertEmpty: (self method: 'a ^ error signal') signalledExceptions
]

{ #category : 'tests' }
BrkMethodTest >> testHarmlessToCall [

	self assert: (self method: 'count ^ count') isHarmlessToCall.
	self assert: (self method: 'count: aNumber count := aNumber') isHarmlessToCall.
	self deny: (self method: 'reset ^ self count: 0') isHarmlessToCall.
	self deny: (self method: 'reset <script> ^ count') isHarmlessToCall
]

{ #category : 'tests' }
BrkMethodTest >> testMethodThatPharoCannotParse [

	self assert: (self method: 'count ^ (3 + ') selector equals: #count
]

{ #category : 'tests' }
BrkMethodTest >> testTransformation [

	self
		assert: (self method: 'a self deprecated: ''Use b'' transformWith: ''`@r a'' -> ''`@r b''') transformation
		equals: '`@r a' -> '`@r b'.
	self assert: (self method: 'a self deprecated: ''Use b''') transformation isNil
]

{ #category : 'tests' }
BrkMethodTest >> testValuesGivenToArgument [

	self assert: ((self method: 'do: aBlock aBlock value: 1 value: 2') valuesGivenToArgument: 1) equals: 2.
	self assert: ((self method: 'do: aBlock aBlock value') valuesGivenToArgument: 1) equals: 0.
	self assert: ((self method: 'do: aBlock aBlock cull: 1') valuesGivenToArgument: 1) isNil.
	self assert: ((self method: 'do: aBlock list do: aBlock') valuesGivenToArgument: 1) isNil
]
