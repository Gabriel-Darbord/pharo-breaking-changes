"
I test where the code of a proof comes from: tests, examples, comments and documentation.
"
Class {
	#name : 'BrkSnippetFinderTest',
	#superclass : 'TestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'tests' }
BrkSnippetFinderTest >> testCallWithNil [

	| finder method |
	finder := BrkSnippetFinder on: BrkVersion new.
	method := BrkMethod class: #Counter source: 'from: a to: b' protocol: ''.
	self assert: (finder callOf: method on: 'Counter basicNew') equals: 'Counter basicNew from: nil to: nil'
]

{ #category : 'tests' }
BrkSnippetFinderTest >> testFindsTestsThatExpectAnException [

	| builder snippets |
	builder := BrkVersionBuilder new.
	builder
		class: #Door;
		method: 'open Locked signal' in: #Door;
		package: 'Counter-Tests';
		class: #DoorTest superclass: #TestCase;
		method: 'testOpen self should: [ Door new open ] raise: Locked' in: #DoorTest;
		method: 'testOther self should: [ Door new open ] raise: Error' in: #DoorTest.
	snippets := (BrkSnippetFinder on: builder version) snippetsHandling: #Locked sending: #open.
	self assert: snippets size equals: 1.
	self assert: (snippets first code includesSubstring: 'Locked')
]

{ #category : 'tests' }
BrkSnippetFinderTest >> testFindsUsesInComments [

	| version snippets |
	version := BrkVersionBuilder new
		           class: #Counter superclass: #Object with: [ :definition |
				           definition comment: 'I count.

	Counter new add: 3

I do not stop.' ];
		           version.
	snippets := (BrkSnippetFinder on: version) snippetsSending: #add: to: nil.
	self assert: snippets size equals: 1.
	self assert: snippets first code equals: 'Counter new add: 3'
]

{ #category : 'tests' }
BrkSnippetFinderTest >> testFindsUsesInTestsWithTheirSetUp [

	| version snippets |
	version := BrkVersionBuilder new
		           package: 'Counter-Tests';
		           class: #CounterTest superclass: #TestCase slots: #( counter );
		           method: 'setUp super setUp. counter := Counter new' in: #CounterTest;
		           method: 'testAdd self assert: (counter add: 3) equals: 3' in: #CounterTest;
		           version.
	snippets := (BrkSnippetFinder on: version) snippetsSending: #add: to: nil.
	self assert: snippets size equals: 1.
	self assert: snippets first code equals: '| counter |
counter := Counter new.
counter add: 3' withUnixLineEndings.
	self assert: snippets first origin equals: 'the test `CounterTest>>#testAdd`'
]
