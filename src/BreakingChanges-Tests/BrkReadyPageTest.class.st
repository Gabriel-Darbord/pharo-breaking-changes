"
I test the pages about the new version selection, on answers written by hand.
"
Class {
	#name : 'BrkReadyPageTest',
	#superclass : 'TestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'private' }
BrkReadyPageTest >> assert: aPage says: lines [

	| contents |
	contents := aPage contents.
	lines do: [ :each |
		self assert: (contents includesSubstring: each) description: [
			'{1} is not in: {2}' format: {
				each.
				contents } ] ]
]

{ #category : 'private' }
BrkReadyPageTest >> pageOf: aProject [

	^ BrkReadyProjectPage for: aProject
]

{ #category : 'tests' }
BrkReadyPageTest >> testReadyProject [

	self assert: (self pageOf: (BrkPaperAnswer new projectNamed: 'o/a' with: #(  ))) contents equals: '# o/a v1.0.0

It is ready: the new version selection resolves it.
' withUnixLineEndings
]

{ #category : 'tests' }
BrkReadyPageTest >> testRepairableProject [

	| paper |
	paper := BrkPaperAnswer new.
	self
		assert: (self pageOf: (paper projectNamed: 'o/a' with: { (paper faultIn: 'o/c' at: 'v2.0.0') }))
		says:
			#( 'It is not ready, for 1 reason. It resolves once the repairs below are made.' '- github://o/b names no version in o/c.'
			   '  - Found by this way: A > o/c.'
			   '  - [o/c v2.0.0, line 7](https://github.com/o/c/blob/v2.0.0/src/BaselineOfX.class.st#L7) asks for it: `spec repository: ''github://o/b''`'
			   '  - **Repair in o/c v2.0.0:** Write `github://o/b:v1.0.0` instead of `github://o/b`.' )
]

{ #category : 'tests' }
BrkReadyPageTest >> testUndecidedProject [

	| paper |
	paper := BrkPaperAnswer new.
	self
		assert: (self pageOf: (paper projectNamed: 'o/a' with: { (paper
			   faultIn: 'o/a'
			   at: 'v1.0.0'
			   repair: 'Repair the baseline.'
			   tried: false) }))
		says: #( 'A person must decide about at least one of them.' '  - **To decide in o/a v1.0.0:** Repair the baseline.' )
]

{ #category : 'tests' }
BrkReadyPageTest >> testUnknownProject [

	| project |
	project := BrkReadyProject named: 'o/a'.
	project problem: 'The resolver did not end in 7 seconds'.
	self assert: (self pageOf: project) says: #( 'I cannot say. The resolver did not end in 7 seconds' )
]
