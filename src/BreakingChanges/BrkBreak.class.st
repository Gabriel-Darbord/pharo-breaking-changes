"
I am one thing that the old version gives to a user and the new version seems to take away. Each kind of break is a subclass of me.

A comparison of the files makes me a candidate. Then scripts run on both versions, and give me a verdict:

- #certain: a script works with the old version and fails with the new one. It is my proof.
- #harmless: the scripts work with both versions, so a user loses nothing.
- #possible: no script could show it.
- #unchecked: nothing ran yet.

	aComparison breaks select: [ :each | each isCertain ]
"
Class {
	#name : 'BrkBreak',
	#superclass : 'Object',
	#instVars : [
		'comparison',
		'replacement',
		'verdict',
		'proof',
		'visibility'
	],
	#category : 'BreakingChanges-Breaks',
	#package : 'BreakingChanges',
	#tag : 'Breaks'
}

{ #category : 'proofs' }
BrkBreak >> acceptsMessage: aString [
	"Whether the error of a snippet speaks about me. A snippet can also fail for another reason."

	^ true
]

{ #category : 'proofs' }
BrkBreak >> acceptsMessage: aString of: aSnippet [
	"Whether the error of a snippet speaks about me. A snippet can also fail for another reason."

	^ aSnippet isQuestion
		  ifTrue: [ aSnippet expectsMessage: aString ]
		  ifFalse: [ self acceptsMessage: aString ]
]

{ #category : 'converting' }
BrkBreak >> asJSON [

	^ OrderedDictionary new
		  at: 'kind' put: self kind;
		  at: 'subject' put: self subject;
		  at: 'text' put: self sentence;
		  at: 'verdict' put: verdict asString;
		  at: 'public' put: self isPublic;
		  at: 'why' put: (visibility ifNil: [ '' ] ifNotNil: [ visibility reason ]);
		  at: 'replacement' put: (replacement ifNotNil: [ replacement asJSON ]);
		  at: 'proof' put: (proof ifNotNil: [ proof asJSON ]);
		  yourself
]

{ #category : 'proofs' }
BrkBreak >> callsFrom: aSnippetFinder [
	"Snippets that use what is gone, as a user does. They run code of the project."

	^ #(  )
]

{ #category : 'accessing' }
BrkBreak >> comparison [

	^ comparison
]

{ #category : 'accessing' }
BrkBreak >> comparison: aComparison [

	comparison := aComparison
]

{ #category : 'explaining' }
BrkBreak >> explains: aTestResult [
	"Whether the test fails because of me."

	^ false
]

{ #category : 'initialization' }
BrkBreak >> initialize [

	super initialize.
	verdict := #unchecked
]

{ #category : 'testing' }
BrkBreak >> isCertain [

	^ verdict = #certain
]

{ #category : 'testing' }
BrkBreak >> isHarmless [

	^ verdict = #harmless
]

{ #category : 'testing' }
BrkBreak >> isPossible [
	"Nothing showed me, and nothing showed that I am harmless."

	^ verdict = #possible or: [ verdict = #unchecked ]
]

{ #category : 'testing' }
BrkBreak >> isPublic [

	^ visibility isNil or: [ visibility isPublic ]
]

{ #category : 'proofs' }
BrkBreak >> isShownBy: aSnippet [
	"The snippet ran alone with both versions."

	^ aSnippet showsBreak and: [ self acceptsMessage: aSnippet message of: aSnippet ]
]

{ #category : 'accessing' }
BrkBreak >> kind [
	"A short name for the JSON answer and for the file of the project."

	^ self subclassResponsibility
]

{ #category : 'printing' }
BrkBreak >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self sentence;
		nextPutAll: ', ';
		nextPutAll: verdict;
		nextPut: $)
]

{ #category : 'accessing' }
BrkBreak >> proof [
	"The snippet that shows me, or nil."

	^ proof
]

{ #category : 'accessing' }
BrkBreak >> proveWith: aSnippet [

	proof := aSnippet.
	verdict := #certain
]

{ #category : 'proofs' }
BrkBreak >> questions [
	"Snippets that ask the version for what is gone. They run nothing of the project, so they are safe. When they work with both versions, I am harmless."

	^ #(  )
]

{ #category : 'accessing' }
BrkBreak >> replacement [

	^ replacement
]

{ #category : 'accessing' }
BrkBreak >> replacement: aReplacement [

	replacement := aReplacement
]

{ #category : 'accessing' }
BrkBreak >> sentence [
	"What happened, in one sentence without a period."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
BrkBreak >> subject [
	"What is broken, as a user names it."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
BrkBreak >> verdict [

	^ verdict
]

{ #category : 'accessing' }
BrkBreak >> verdict: aSymbol [

	verdict := aSymbol
]

{ #category : 'accessing' }
BrkBreak >> visibility [

	^ visibility
]

{ #category : 'accessing' }
BrkBreak >> visibility: aVisibility [

	visibility := aVisibility
]

{ #category : 'visibility' }
BrkBreak >> visibilityIn: someRules [
	"What stands in a baseline is made for users."

	^ BrkVisibility public: 'a baseline is written for users'
]
