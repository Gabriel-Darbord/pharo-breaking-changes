"
I am a comparison in a test. No image runs: the test says which breaks are certain and how the old tests ended.

	(BrkPaperCheck old: oldVersion new: newVersion) proveAll; advice
"
Class {
	#name : 'BrkPaperCheck',
	#superclass : 'BrkCheck',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'instance creation' }
BrkPaperCheck class >> old: aVersion new: anotherVersion [

	^ (self in: nil) compare: aVersion with: anotherVersion
]

{ #category : 'initialization' }
BrkPaperCheck >> compare: aVersion with: anotherVersion [

	oldLabel := 'v1.0.0'.
	newLabel := 'v2.0.0'.
	old := BrkPaperVersion of: aVersion.
	new := BrkPaperVersion of: anotherVersion.
	settings := BrkSettings new.
	comparison := BrkComparison old: aVersion new: anotherVersion.
	breaks addAll: comparison breaks.
	self sayWhatIsPublic
]

{ #category : 'proving' }
BrkPaperCheck >> fail: aTestName with: aMessage [

	tests := BrkOldTests old: old new: new.
	tests failures add: (BrkTestResult from: {
				 ('test' -> aTestName).
				 ('outcome' -> 'failure').
				 ('exception' -> 'TestFailure').
				 ('message' -> aMessage) } asDictionary)
]

{ #category : 'proving' }
BrkPaperCheck >> proveAll [

	breaks do: [ :each |
			| snippet |
			snippet := BrkSnippet code: 'Counter new use' origin: 'the test `CounterTest>>#testUse`'.
			snippet newRun: (BrkRun status: 1 log: 'It is not there').
			each proveWith: snippet ]
]
