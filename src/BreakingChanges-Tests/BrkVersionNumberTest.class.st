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
BrkVersionNumberTest >> testIsBefore [

	| number |
	number := BrkVersionNumber from: 'v1.4.2'.
	#( 'v1.4.3' 'v1.10.0' 'v2.0.0' ) do: [ :each | self assert: (number isBefore: (BrkVersionNumber from: each)) ].
	#( 'v1.4.2' 'v1.4.1' 'v0.9.0' ) do: [ :each | self deny: (number isBefore: (BrkVersionNumber from: each)) ]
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
