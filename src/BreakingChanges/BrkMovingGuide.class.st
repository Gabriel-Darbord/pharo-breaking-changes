"
I am the draft of the page 'How to move to the new version', for the users of the project. What `BrkRewriteScript` can do comes first.

	(BrkMovingGuide for: check) contents
"
Class {
	#name : 'BrkMovingGuide',
	#superclass : 'BrkDocument',
	#category : 'BreakingChanges-Answer',
	#package : 'BreakingChanges',
	#tag : 'Answer'
}

{ #category : 'accessing' }
BrkMovingGuide >> fileName [

	^ 'moving.md'
]

{ #category : 'private' }
BrkMovingGuide >> readable: aPattern [
	"A user knows no pattern variables: `@receiver add: `@argument1."

	^ aPattern copyWithoutAll: '`@'
]

{ #category : 'writing' }
BrkMovingGuide >> writeBehaviour [

	check behaviourChanges ifEmpty: [ ^ self ].
	self title: 'What behaves in another way' level: 2.
	self line: 'These tests of the old version describe it.'.
	stream lf.
	self
		items: check behaviourChanges
		do: [ :each |
				self line: ('- `{1}`: {2}' format: {
							 each name.
							 each message }) ]
		ifMore: [ :rest | self line: ('- and {1} more' format: { rest }) ]
]

{ #category : 'writing' }
BrkMovingGuide >> writeChanges [

	| breaks |
	breaks := check certainBreaks , check possibleBreaks reject: [ :each |
		          each replacement isNotNil and: [ each replacement isAutomatic ] ].
	breaks ifEmpty: [ ^ self ].
	self title: 'What you must change yourself' level: 2.
	breaks do: [ :each |
			self line: ('- {1}.{2}' format: {
						 each sentence.
						 (each replacement ifNil: [ '' ] ifNotNil: [ :replacement | ' {1}.' format: { replacement advice } ]) }).
			self writeExample: each ]
]

{ #category : 'writing' }
BrkMovingGuide >> writeContents [

	self
		title: ('Move from {1} to {2}' format: {
					 check oldLabel.
					 check newLabel })
		level: 1.
	(check certainBreaks isEmpty and: [ check possibleBreaks isEmpty and: [ check behaviourChanges isEmpty ] ]) ifTrue: [
		^ self line: 'You have nothing to change.' ].
	self writeRewrites.
	self writeChanges.
	self writeBehaviour
]

{ #category : 'writing' }
BrkMovingGuide >> writeExample: aBreak [
	"A question of the tool says nothing to a user."

	(aBreak proof isNil or: [ aBreak proof isQuestion ]) ifTrue: [ ^ self ].
	stream lf.
	self line: '  This no longer works:'.
	stream lf.
	self code: aBreak proof code indent: 2.
	stream lf
]

{ #category : 'writing' }
BrkMovingGuide >> writeRewrites [

	| replacements |
	replacements := check rewrites.
	replacements ifEmpty: [ ^ self ].
	self title: 'What Pharo can change for you' level: 2.
	self line:
		('The script `{1}` changes your methods, when nothing else has a method of the old name. Its first lines say how to run it.'
			 format: { (BrkRewriteScript for: check) fileName }).
	stream lf.
	self line: '| Before | After |'.
	self line: '| --- | --- |'.
	replacements do: [ :each |
			self line: ('| `{1}` | `{2}` |' format: {
						 (self readable: each pattern).
						 (self readable: each newPattern) }) ]
]
