"
I test what the failures of the old tests say. No image runs: I write the failures myself.
"
Class {
	#name : 'BrkOldTestsTest',
	#superclass : 'TestCase',
	#instVars : [
		'builder',
		'tests'
	],
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'running' }
BrkOldTestsTest >> setUp [

	| version |
	super setUp.
	builder := BrkVersionBuilder new.
	builder
		package: 'Counter';
		class: #Counter;
		package: 'Counter-Tests';
		class: #CounterTest superclass: #TestCase;
		class: #CounterMock.
	version := BrkPaperVersion of: builder version.
	tests := BrkOldTests old: version new: version
]

{ #category : 'private' }
BrkOldTestsTest >> test: aName misses: aSelector in: aClassName [

	tests failures add: (BrkTestResult from: {
				 ('test' -> aName).
				 ('outcome' -> 'error').
				 ('receiver' -> aClassName).
				 ('selector' -> aSelector) } asDictionary)
]

{ #category : 'tests' }
BrkOldTestsTest >> testEachRequiredMessageIsNamedOnce [

	self test: 'CounterTest>>#testAdd' misses: 'reset' in: 'CounterMock'.
	self test: 'CounterTest>>#testDrop' misses: 'reset' in: 'CounterMock'.
	self test: 'CounterTest>>#testOpen' misses: 'open' in: 'CounterMock class'.
	self
		assert: (tests requiredMessages collect: [ :each | each subject ] as: Array)
		equals: #( 'CounterMock>>#reset' 'CounterMock class>>#open' )
]

{ #category : 'tests' }
BrkOldTestsTest >> testObjectOfTheProjectIsNoUser [

	self test: 'CounterTest>>#testAdd' misses: 'reset' in: 'Counter'.
	self test: 'CounterTest>>#testNil' misses: 'reset' in: 'UndefinedObject'.
	self assertEmpty: tests requiredMessages
]

{ #category : 'tests' }
BrkOldTestsTest >> testRequiredMessageIsPossible [

	| break |
	self test: 'CounterTest>>#testAdd' misses: 'reset' in: 'CounterMock'.
	break := tests requiredMessages first.
	self assert: break isPossible.
	self assert: (break visibilityIn: nil) isPublic.
	tests explainWith: { break }.
	self assertEmpty: tests behaviourChanges.
	self assertEmpty: tests requiredMessages
]
