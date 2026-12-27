"
I test which version number is honest for a check.
"
Class {
	#name : 'BrkAdviceTest',
	#superclass : 'TestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'private' }
BrkAdviceTest >> checkWith: aBlock [
	"The block changes the old and the new version, which have the same class."

	| old new |
	old := BrkVersionBuilder new.
	new := BrkVersionBuilder new.
	{
		old.
		new } do: [ :each |
			each
				class: #Counter;
				method: 'add ^ 1' in: #Counter ].
	aBlock value: old value: new.
	^ BrkPaperCheck old: old version new: new version
]

{ #category : 'tests' }
BrkAdviceTest >> testCertainBreakIsMajor [

	| check |
	check := self checkWith: [ :old :new | old method: 'drop ^ 2' in: #Counter ].
	check proveAll.
	self assert: check advice level equals: #major.
	self assert: check advice nextVersion equals: 'v2.0.0'.
	self deny: (check advice allows: #minor).
	self assert: (check advice allows: #major)
]

{ #category : 'tests' }
BrkAdviceTest >> testInternalBreakIsAPatch [

	| check |
	check := self checkWith: [ :old :new | old method: 'drop ^ 2' in: #Counter protocol: 'private' ].
	check proveAll.
	self assert: check internalBreaks size equals: 1.
	self assert: check advice level equals: #patch
]

{ #category : 'tests' }
BrkAdviceTest >> testNewDeprecationIsMinor [

	self
		assert: (self checkWith: [ :old :new | new method: 'add self deprecated: ''Use another''. ^ 1' in: #Counter ]) advice level
		equals: #minor
]

{ #category : 'tests' }
BrkAdviceTest >> testNewMethodIsMinor [

	self assert: (self checkWith: [ :old :new | new method: 'drop ^ 2' in: #Counter ]) advice level equals: #minor
]

{ #category : 'tests' }
BrkAdviceTest >> testNoAdviceWithoutBothImages [

	| check |
	check := self checkWith: [ :old :new |  ].
	check new problem: 'It does not load'.
	self assert: check advice level isNil.
	self assert: check advice nextVersion isNil.
	self deny: (check advice allows: #major)
]

{ #category : 'tests' }
BrkAdviceTest >> testNothingIsAPatch [

	self assert: (self checkWith: [ :old :new |  ]) advice level equals: #patch
]

{ #category : 'tests' }
BrkAdviceTest >> testPossibleBreakDoesNotDecide [

	| check |
	check := self checkWith: [ :old :new | old method: 'drop ^ 2' in: #Counter ].
	self assert: check possibleBreaks size equals: 1.
	self assert: check advice level equals: #patch
]
