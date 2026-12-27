"
I am the answer for a person, as Markdown. What is certain, what is only possible, what is internal and what behaves in another way are separate lists, because they ask for other decisions.

	(BrkReport for: check) contents
"
Class {
	#name : 'BrkReport',
	#superclass : 'BrkDocument',
	#category : 'BreakingChanges-Answer',
	#package : 'BreakingChanges',
	#tag : 'Answer'
}

{ #category : 'accessing' }
BrkReport >> fileName [

	^ 'report.md'
]

{ #category : 'writing' }
BrkReport >> writeAdvice [

	| advice |
	advice := check advice.
	advice level ifNil: [ ^ self line: ('There is no advice about the version number: {1}.' format: { advice reason }) ].
	self line: ('**This is a {1} change**{2}, because {3}.' format: {
				 advice level.
				 (advice nextVersion ifNil: [ '' ] ifNotNil: [ :next | ', so the next version is at least ' , next ]).
				 advice reason })
]

{ #category : 'writing' }
BrkReport >> writeBehaviourChanges [

	| changes |
	changes := check behaviourChanges.
	changes ifEmpty: [ ^ self ].
	self title: 'Changes of behaviour' level: 2.
	self line:
		'These tests of the old version pass with its code, and fail with the new code. No break of this report explains them.'.
	stream lf.
	self
		items: changes
		do: [ :each |
				self line: ('- `{1}`: {2}' format: {
							 each name.
							 each message }) ]
		ifMore: [ :rest | self line: ('- and {1} more' format: { rest }) ]
]

{ #category : 'writing - parts' }
BrkReport >> writeBreak: aBreak [

	stream lf.
	self writeHead: aBreak.
	aBreak proof ifNil: [ ^ self ].
	stream lf.
	self code: aBreak proof code indent: 2.
	stream lf.
	self line: ('  The new version says: `{1}`. The code comes from {2}.' format: {
				 (aBreak proof message copyWithout: $`).
				 aBreak proof origin })
]

{ #category : 'writing' }
BrkReport >> writeCertainBreaks [

	check certainBreaks ifEmpty: [ ^ self ].
	self title: 'Certain breaks' level: 2.
	self line: 'The code under each of them works with the old version and fails with the new one.'.
	check certainBreaks do: [ :each | self writeBreak: each ]
]

{ #category : 'writing' }
BrkReport >> writeContents [

	self
		title: ('From {1} to {2}' format: {
					 check oldLabel.
					 check newLabel })
		level: 1.
	self writeAdvice.
	self writeCertainBreaks.
	self writePossibleBreaks.
	self writeBehaviourChanges.
	self writeInternalBreaks.
	self writeNews.
	self writeLimits
]

{ #category : 'writing - parts' }
BrkReport >> writeHead: aBreak [

	self line: ('- {1}.{2}' format: {
				 aBreak sentence.
				 (aBreak replacement ifNil: [ '' ] ifNotNil: [ :replacement | ' {1}.' format: { replacement sentence } ]) })
]

{ #category : 'writing' }
BrkReport >> writeInternalBreaks [

	check internalBreaks ifEmpty: [ ^ self ].
	self title: 'Internal changes' level: 2.
	self line: 'These do not count for the version number. Each line says why.'.
	stream lf.
	self
		items: check internalBreaks
		do: [ :each |
				self line: ('- {1}. Not public: {2}.' format: {
							 each sentence.
							 each visibility reason }) ]
		ifMore: [ :rest | self line: ('- and {1} more' format: { rest }) ]
]

{ #category : 'writing' }
BrkReport >> writeLimits [
	"What the answer rests on."

	self title: 'What was checked' level: 2.
	check tests ifNotNil: [ :tests |
			self line: ('- Old tests that pass with the old code, and ran again with the new code: {1}.' format: { tests count }).
			tests unstable ifNotEmpty: [ :names |
					self line: ('- These tests do not always end in the same way, and are not counted: {1}.' format:
							 { (', ' join: (names collect: [ :each | '`{1}`' format: { each } ])) }) ] ].
	check harmlessCount = 0 ifFalse: [
			self line: ('- Pieces that are gone from the files, but that a user still finds in Pharo or in another class: {1}.' format:
					 { check harmlessCount }) ].
	check problems do: [ :each | self line: '- ' , each ].
	check isComplete ifFalse: [ self line: '- One version does not load here, so no code of the project ran. Every break in its code is only possible.' ]
]

{ #category : 'writing' }
BrkReport >> writeNews [

	| deprecations |
	check additions ifNotEmpty: [ :additions |
			self title: 'New' level: 2.
			self
				items: additions
				do: [ :each | self line: ('- `{1}`' format: { each }) ]
				ifMore: [ :rest | self line: ('- and {1} more' format: { rest }) ] ].
	deprecations := check deprecations.
	deprecations ifEmpty: [ ^ self ].
	self title: 'Newly deprecated' level: 2.
	self
		items: deprecations
		do: [ :each | self line: ('- `{1}`' format: { each name }) ]
		ifMore: [ :rest | self line: ('- and {1} more' format: { rest }) ]
]

{ #category : 'writing' }
BrkReport >> writePossibleBreaks [

	check possibleBreaks ifEmpty: [ ^ self ].
	self title: 'Possible breaks' level: 2.
	self line: 'No code shows these. Read them before you decide.'.
	stream lf.
	self writeShort: check possibleBreaks
]

{ #category : 'writing - parts' }
BrkReport >> writeShort: breaks [

	self items: breaks do: [ :each | self writeHead: each ] ifMore: [ :rest | self line: ('- and {1} more' format: { rest }) ]
]
