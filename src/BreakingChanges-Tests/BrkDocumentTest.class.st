"
I test the report, the JSON answer, the drafts and the script for users. A paper check stands for one that ran.
"
Class {
	#name : 'BrkDocumentTest',
	#superclass : 'TestCase',
	#instVars : [
		'check'
	],
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'private' }
BrkDocumentTest >> assert: aClass says: lines [

	| contents |
	contents := self contentsOf: aClass.
	lines do: [ :each |
			self assert: (contents includesSubstring: each) description: [
					'{1} is not in: {2}' format: {
							each.
							contents } ] ]
]

{ #category : 'private' }
BrkDocumentTest >> contentsOf: aClass [

	^ (aClass for: check) contents
]

{ #category : 'running' }
BrkDocumentTest >> setUp [
	"One method has a new name, one is gone, one is new, and one test ends in another way."

	| old new |
	super setUp.
	old := BrkVersionBuilder new.
	new := BrkVersionBuilder new.
	{
		old.
		new } do: [ :each | each class: #Counter superclass: #Object slots: #( count ) ].
	old
		method: 'add: aNumber count := count + aNumber. self changed: #count' in: #Counter;
		method: 'drop ^ 2' in: #Counter.
	new
		method: 'increaseBy: aNumber count := count + aNumber. self changed: #count' in: #Counter;
		method: 'reset count := 0' in: #Counter.
	check := BrkPaperCheck old: old version new: new version.
	check proveAll.
	check fail: 'CounterTest>>#testPrint' with: 'Got ''3'' instead of ''three''.'
]

{ #category : 'tests' }
BrkDocumentTest >> testAnswerFile [

	| answer breaks |
	answer := STONJSON fromString: (self contentsOf: BrkAnswerFile).
	self assert: (answer at: 'level') equals: 'major'.
	self assert: (answer at: 'nextVersion') equals: 'v2.0.0'.
	self assert: (answer at: 'added') equals: #( 'Counter>>#increaseBy:' 'Counter>>#reset' ).
	self assert: ((answer at: 'behaviour') first at: 'test') equals: 'CounterTest>>#testPrint'.
	breaks := answer at: 'breaks'.
	self assertCollection: (breaks collect: [ :each | each at: 'subject' ]) hasSameElements: #( 'Counter>>#add:' 'Counter>>#drop' ).
	breaks do: [ :each | self assert: (each at: 'verdict') equals: 'certain' ]
]

{ #category : 'tests' }
BrkDocumentTest >> testChangelog [

	self
		assert: BrkChangelogDraft
		says: #( '## v2.0.0' '### Removed' '- `Counter>>#drop` is gone.' '### Changed' '### Added' '- `Counter>>#reset`.' )
]

{ #category : 'tests' }
BrkDocumentTest >> testMovingGuide [

	self
		assert: BrkMovingGuide
		says: #( '# Move from v1.0.0 to v2.0.0' '| `receiver add: argument1` | `receiver increaseBy: argument1` |'
			   '- `Counter>>#drop` is gone.' '- `CounterTest>>#testPrint`' )
]

{ #category : 'tests' }
BrkDocumentTest >> testMovingGuideWithoutBreaks [

	check := BrkPaperCheck old: BrkVersionBuilder new version new: BrkVersionBuilder new version.
	self assert: BrkMovingGuide says: #( 'You have nothing to change.' )
]

{ #category : 'tests' }
BrkDocumentTest >> testReport [

	self assert: BrkReport says: #( '# From v1.0.0 to v2.0.0' '**This is a major change**, so the next version is at least v2.0.0'
		   '- `Counter>>#drop` is gone.' 'Use `Counter>>#increaseBy:`' '- `CounterTest>>#testPrint`: TestFailure: Got ''3'' instead of ''three''.'
		   '- `Counter>>#reset`' )
]

{ #category : 'tests' }
BrkDocumentTest >> testRewriteScriptIsCode [
	"The script is a file for `st`, so the compiler sees it only there."

	| contents |
	contents := self contentsOf: BrkRewriteScript.
	self assert: (contents includesSubstring: '#( ''`@receiver add: `@argument1'' ''`@receiver increaseBy: `@argument1'' )').
	self deny: (OCParser parseFaultyExpression: contents) isFaulty
]

{ #category : 'tests' }
BrkDocumentTest >> testWritesAllFiles [

	| folder |
	folder := FileSystem memory root / 'answer'.
	BrkDocument writeAllFor: check in: folder.
	self
		assertCollection: (folder files collect: [ :each | each basename ])
		hasSameElements: #( 'report.md' 'report.json' 'changelog.md' 'moving.md' 'rewrites.st' )
]
