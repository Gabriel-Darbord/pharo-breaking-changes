"
I test version numbers, and what the step from one to another promises.
"
Class {
	#name : 'BrkVersionNumberTest',
	#superclass : 'TestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'tests' }
BrkVersionNumberTest >> testIsAfter [

	| ordered |
	ordered := #( 'v0.9.0' 'v1.4.1' 'v1.4.2-alpha' 'v1.4.2-beta.2' 'v1.4.2-beta.10' 'v1.4.2-beta.10.1' 'v1.4.2' 'v1.4.2.1' 'v1.10.0'
	              'v2.0.0' ) collect: [ :each | BrkVersionNumber from: each ].
	ordered withIndexDo: [ :each :index |
		ordered withIndexDo: [ :other :otherIndex | self assert: (each isAfter: other) equals: index > otherIndex ] ]
]

{ #category : 'tests' }
BrkVersionNumberTest >> testIsAfterDoesNotReadThePrefix [

	| number |
	number := BrkVersionNumber from: 'v1.4.0'.
	#( '1.4.0' 'V1.4.0' 'v1.4' '1.4.0.0' ) do: [ :each |
			self deny: ((BrkVersionNumber from: each) isAfter: number).
			self deny: (number isAfter: (BrkVersionNumber from: each)) ].
	self assert: ((BrkVersionNumber from: '1.4.1') isAfter: number)
]

{ #category : 'tests' }
BrkVersionNumberTest >> testLevelTo [

	| old |
	old := BrkVersionNumber from: 'v1.4.2'.
	self assert: (old levelTo: (BrkVersionNumber from: 'v1.4.3')) equals: #patch.
	self assert: (old levelTo: (BrkVersionNumber from: 'v1.5.0')) equals: #minor.
	self assert: (old levelTo: (BrkVersionNumber from: 'v2.0.0')) equals: #major
]

{ #category : 'tests' }
BrkVersionNumberTest >> testLevelToBeforeOne [
	"Before 1.0.0, the second number says that something breaks."

	self assert: ((BrkVersionNumber from: '0.4.2') levelTo: (BrkVersionNumber from: '0.5.0')) equals: #major.
	self assert: ((BrkVersionNumber from: '0.4.2') levelTo: (BrkVersionNumber from: '0.4.3')) equals: #minor
]

{ #category : 'tests' }
BrkVersionNumberTest >> testNext [

	| old |
	old := BrkVersionNumber from: 'v1.4.2'.
	self assert: (old next: #patch) asString equals: 'v1.4.3'.
	self assert: (old next: #minor) asString equals: 'v1.5.0'.
	self assert: (old next: #major) asString equals: 'v2.0.0'
]

{ #category : 'tests' }
BrkVersionNumberTest >> testNextBeforeOne [

	self assert: ((BrkVersionNumber from: '0.4.2') next: #major) asString equals: '0.5.0'
]

{ #category : 'tests' }
BrkVersionNumberTest >> testReadsShortNumbers [

	self assert: (BrkVersionNumber from: 'v3.1') asString equals: 'v3.1.0'.
	self assert: (BrkVersionNumber from: 'v2.0.0-beta') asString equals: 'v2.0.0'
]

{ #category : 'tests' }
BrkVersionNumberTest >> testRefusesOtherNames [

	#( 'main' 'v2.x.x' 'Pharo13' 'release' '' ) do: [ :each | self assert: (BrkVersionNumber from: each) isNil ]
]
