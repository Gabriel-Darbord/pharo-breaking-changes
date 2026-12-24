"
I decide which breaks are certain. A break is certain when a few lines of code work with the old version and fail with the new one, each time in a new process of an image that does not hold the tool.

I first ask many snippets in one process, only to find the good ones quickly. Then I run each good one alone, with both versions, and believe only that.

	(BrkProver old: loadedOld new: loadedNew) prove: comparison breaks
"
Class {
	#name : 'BrkProver',
	#superclass : 'Object',
	#instVars : [
		'old',
		'new',
		'finder',
		'count'
	],
	#category : 'BreakingChanges-Proof',
	#package : 'BreakingChanges',
	#tag : 'Proof'
}

{ #category : 'instance creation' }
BrkProver class >> old: aLoadedVersion new: anotherLoadedVersion [

	^ self new setOld: aLoadedVersion new: anotherLoadedVersion
]

{ #category : 'private' }
BrkProver >> confirm: aBreak with: snippets [

	snippets do: [ :each |
			self run: each.
			(each showsBreak and: [ aBreak acceptsMessage: each message of: each ]) ifTrue: [ ^ aBreak proveWith: each ] ].
	aBreak verdict: #possible
]

{ #category : 'proving' }
BrkProver >> prove: breaks [
	"A real use says more than a question, so I look for one first among the good snippets."

	| questions calls answers |
	questions := self snippetsFor: breaks with: [ :each | each questions ].
	answers := self tryAll: questions.
	self setAsideHarmless: questions answers: answers.
	calls := self snippetsFor: (breaks reject: [ :each | each isHarmless ]) with: [ :each | each callsFrom: finder ].
	answers addAll: (self tryAll: calls).
	breaks do: [ :each |
			each isHarmless ifFalse: [
					self
						confirm: each
						with: ((calls at: each) , (questions at: each) select: [ :snippet | self snippet: snippet mayShow: each in: answers ]) ] ]
]

{ #category : 'proving' }
BrkProver >> run: aSnippet [
	"In two new processes, one after the other: some projects open a port when their image starts, and two of them would disturb each other."

	| runs |
	count := count + 1.
	runs := {
		        old.
		        new } collect: [ :each | each image run: aSnippet script named: 'proof-' , count asString for: 20 ].
	aSnippet
		oldRun: runs first;
		newRun: runs second
]

{ #category : 'private' }
BrkProver >> setAsideHarmless: snippets answers: answers [
	"The user finds it in the new version all the same: in a superclass, in Pharo, or under a name that still answers."

	snippets keysAndValuesDo: [ :break :questions |
			(questions isNotEmpty and: [ questions allSatisfy: [ :each | (answers at: each) = #( nil nil ) ] ]) ifTrue: [
				break verdict: #harmless ] ]
]

{ #category : 'initialization' }
BrkProver >> setOld: aLoadedVersion new: anotherLoadedVersion [

	old := aLoadedVersion.
	new := anotherLoadedVersion.
	count := 0.
	finder := BrkSnippetFinder on: old version
]

{ #category : 'private' }
BrkProver >> snippet: aSnippet mayShow: aBreak in: answers [

	^ (answers at: aSnippet) first isNil and: [
		  (answers at: aSnippet) second isNotNil and: [ aBreak acceptsMessage: (answers at: aSnippet) second of: aSnippet ] ]
]

{ #category : 'private' }
BrkProver >> snippetsFor: breaks with: aBlock [

	| snippets |
	snippets := IdentityDictionary new.
	breaks do: [ :each | snippets at: each put: (aBlock value: each) asArray ].
	^ snippets
]

{ #category : 'private' }
BrkProver >> tryAll: snippets [
	"For each snippet, the error of the old version and the one of the new version. Nil means that it works."

	| all codes oldErrors newErrors answers |
	all := snippets values flatCollect: [ :each | each ] as: Array.
	codes := all collect: [ :each | each code ].
	oldErrors := old errorsOf: codes.
	newErrors := new errorsOf: codes.
	answers := IdentityDictionary new.
	all withIndexDo: [ :each :index |
			answers at: each put: {
					(oldErrors at: index).
					(newErrors at: index) } ].
	^ answers
]
