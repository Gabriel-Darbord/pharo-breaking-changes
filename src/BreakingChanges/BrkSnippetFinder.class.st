"
I look for real uses of a method: in the tests of the project, in its examples, in the comments of its classes and in its documentation. From such a use I cut the few statements that it needs, so that they run alone.

	(BrkSnippetFinder on: oldVersion) snippetsSending: #add: to: aClass

For the test

	testAdd
		| list |
		list := OrderedCollection new.
		self assert: (list add: 3) equals: 3

I answer the snippet

	| list |
	list := OrderedCollection new.
	list add: 3
"
Class {
	#name : 'BrkSnippetFinder',
	#superclass : 'Object',
	#instVars : [
		'version',
		'uses',
		'limit'
	],
	#category : 'BreakingChanges-Proof',
	#package : 'BreakingChanges',
	#tag : 'Proof'
}

{ #category : 'instance creation' }
BrkSnippetFinder class >> on: aVersion [

	^ self new setVersion: aVersion
]

{ #category : 'accessing' }
BrkSnippetFinder >> callOf: aMethod on: aReceiverText [
	"With nil for each argument."

	| selector |
	selector := aMethod selector.
	selector isUnary ifTrue: [
			^ '{1} {2}' format: {
					  aReceiverText.
					  selector } ].
	selector isBinary ifTrue: [
			^ '{1} {2} nil' format: {
					  aReceiverText.
					  selector } ].
	^ '{1} {2}' format: {
			  aReceiverText.
			  (' ' join: (selector keywords collect: [ :each | each , ' nil' ])) }
]

{ #category : 'private' }
BrkSnippetFinder >> codeBlocksIn: aText [
	"Lines that begin with a tab or four spaces, or that stand between fences."

	| blocks current isFenced |
	blocks := OrderedCollection new.
	current := OrderedCollection new.
	isFenced := false.
	aText lines do: [ :line |
			| isCode |
			isCode := isFenced or: [ (line beginsWith: String tab) or: [ line beginsWith: '    ' ] ].
			(line beginsWith: '```') ifTrue: [
					isFenced := isFenced not.
					isCode := false ].
			isCode
				ifTrue: [ current add: line ]
				ifFalse: [
						blocks add: current.
						current := OrderedCollection new ] ].
	blocks add: current.
	^ blocks select: [ :each | each isNotEmpty ] thenCollect: [ :each | String lf join: each ]
]

{ #category : 'private' }
BrkSnippetFinder >> collectUses [

	uses := Dictionary new.
	version classes do: [ :each |
			each isTestClass
				ifTrue: [ self collectUsesInTests: each ]
				ifFalse: [
						self collectUsesInExamples: each.
						self collectUsesInText: each comment from: ('the comment of `{1}`' format: { each name }) ] ].
	version documentationFiles do: [ :each |
			self
				collectUsesInText: ([ each contents ]
						 on: Error
						 do: [ :error | '' ])
				from: ('the documentation, in `{1}`' format: { each basename }) ]
]

{ #category : 'private' }
BrkSnippetFinder >> collectUsesIn: aSequenceNode after: preparation from: aPlace [

	| statements |
	statements := preparation asArray , aSequenceNode statements.
	aSequenceNode allChildren do: [ :each |
			each isMessage ifTrue: [
				(uses at: each selector asSymbol ifAbsentPut: [ OrderedCollection new ]) add: each -> (statements -> aPlace) ] ]
]

{ #category : 'private' }
BrkSnippetFinder >> collectUsesInExamples: aClass [

	aClass methods do: [ :each |
		each isExample ifTrue: [ self collectUsesIn: each ast body after: #(  ) from: ('the example `{1}`' format: { each name }) ] ]
]

{ #category : 'private' }
BrkSnippetFinder >> collectUsesInTests: aTestClass [

	| preparation |
	preparation := OrderedCollection new.
	aTestClass withSuperclasses reverseDo: [ :each |
		(each localMethod: #setUp classSide: false) ifNotNil: [ :method | preparation addAll: method ast body statements ] ].
	aTestClass methods do: [ :each |
			(each selector beginsWith: 'test') ifTrue: [
				self collectUsesIn: each ast body after: preparation from: ('the test `{1}`' format: { each name }) ] ]
]

{ #category : 'private' }
BrkSnippetFinder >> collectUsesInText: aText from: aPlace [
	"Text that is not code is left out by the parser."

	(self codeBlocksIn: aText) do: [ :each |
			| tree |
			tree := [ OCParser parseExpression: each ]
				        on: Error
				        do: [ :error | error return: nil ].
			(tree isNil or: [ tree isFaulty ]) ifFalse: [
					tree isSequence ifFalse: [ tree := OCSequenceNode statements: { tree } ].
					self collectUsesIn: tree after: #(  ) from: aPlace ] ]
]

{ #category : 'initialization' }
BrkSnippetFinder >> setVersion: aVersion [

	version := aVersion.
	limit := 5
]

{ #category : 'private' }
BrkSnippetFinder >> snippetsFrom: someUses with: aBlock [

	| snippets |
	snippets := OrderedCollection new.
	someUses do: [ :use |
			(aBlock value: (BrkSlice of: use key in: use value key)) ifNotNil: [ :code |
				(snippets anySatisfy: [ :each | each code = code ]) ifFalse: [ snippets add: (BrkSnippet code: code origin: use value value) ] ] ].
	^ (snippets sorted: [ :a :b | a code size <= b code size ]) first: (snippets size min: limit)
]

{ #category : 'accessing' }
BrkSnippetFinder >> snippetsHandling: anExceptionName sending: aSelector [
	"Tests that expect the exception."

	| expected |
	expected := (self usesOf: aSelector) select: [ :use |
			            use key allParents anySatisfy: [ :each |
					            each isMessage and: [
							            (each selector beginsWith: 'should:raise:') and: [
								            each arguments second isVariable and: [ each arguments second name asString = anExceptionName asString ] ] ] ] ].
	^ self snippetsFrom: expected with: [ :slice | slice codeHandling: anExceptionName ]
]

{ #category : 'accessing' }
BrkSnippetFinder >> snippetsSending: aSelector to: aClass [
	"The shortest first. I cannot know who gets the message; the run says it."

	^ self snippetsFrom: (self usesOf: aSelector) with: [ :slice | slice code ]
]

{ #category : 'accessing' }
BrkSnippetFinder >> usedSelectors [
	"All the messages that the tests, the examples and the documentation send."

	uses ifNil: [ self collectUses ].
	^ uses keys
]

{ #category : 'private' }
BrkSnippetFinder >> usesOf: aSelector [
	"Associations of the message node with the statements around it and the place where I found it."

	uses ifNil: [ self collectUses ].
	^ uses at: aSelector ifAbsent: [ #(  ) ]
]
