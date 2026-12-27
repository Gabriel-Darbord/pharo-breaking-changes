"
I am the draft of an entry for the changelog of the project, with the headings of Keep a Changelog. The author knows why things changed, so the author must finish it.

	(BrkChangelogDraft for: check) contents
"
Class {
	#name : 'BrkChangelogDraft',
	#superclass : 'BrkDocument',
	#category : 'BreakingChanges-Answer',
	#package : 'BreakingChanges',
	#tag : 'Answer'
}

{ #category : 'accessing' }
BrkChangelogDraft >> fileName [

	^ 'changelog.md'
]

{ #category : 'writing' }
BrkChangelogDraft >> section: aTitle with: texts [

	texts ifEmpty: [ ^ self ].
	self title: aTitle level: 3.
	self
		items: texts
		do: [ :each | self line: ('- {1}.' format: { each }) ]
		ifMore: [ :rest | self line: ('- And {1} more.' format: { rest }) ]
]

{ #category : 'private' }
BrkChangelogDraft >> textOf: aBreak [

	^ aBreak replacement ifNil: [ aBreak sentence ] ifNotNil: [ :replacement |
			  '{1}. {2}' format: {
					  aBreak sentence.
					  replacement advice } ]
]

{ #category : 'private' }
BrkChangelogDraft >> version [

	^ (BrkVersionNumber from: check newLabel)
		  ifNil: [ check advice nextVersion ifNil: [ 'Unreleased' ] ]
		  ifNotNil: [ check newLabel ]
]

{ #category : 'writing' }
BrkChangelogDraft >> writeContents [

	self title: self version level: 2.
	self section: 'Removed' with: (check certainBreaks collect: [ :each | self textOf: each ]).
	self section: 'To check, and then to keep or to delete' with: (check possibleBreaks collect: [ :each | self textOf: each ]).
	self section: 'Changed' with: (check behaviourChanges collect: [ :each | 'What `{1}` tests' format: { each name } ]).
	self section: 'Deprecated' with: (check deprecations collect: [ :each | '`{1}`' format: { each name } ]).
	self section: 'Added' with: (check additions collect: [ :each | '`{1}`' format: { each } ])
]
