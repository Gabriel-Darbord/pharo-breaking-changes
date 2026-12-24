"
I cut the statements that one message needs out of a longer method.

I begin with the biggest expression around the message that does not use `self`: in a test, `self` is the test, which the user does not have. Then I go back through the statements before it and keep those that make the variables of what I already have. I have no code when a variable comes from nowhere, or from `self`.

	(BrkSlice of: aMessageNode in: statementNodes) code
"
Class {
	#name : 'BrkSlice',
	#superclass : 'Object',
	#instVars : [
		'node',
		'statements',
		'wanted',
		'kept',
		'variables'
	],
	#category : 'BreakingChanges-Proof',
	#package : 'BreakingChanges',
	#tag : 'Proof'
}

{ #category : 'instance creation' }
BrkSlice class >> of: aNode in: aCollection [

	^ self new setNode: aNode statements: aCollection
]

{ #category : 'accessing' }
BrkSlice >> code [
	"Nil when the message cannot run alone."

	^ self codeAround: self expression
]

{ #category : 'private' }
BrkSlice >> codeAround: anExpression [

	^ self codeAround: anExpression with: [ :text | text ]
]

{ #category : 'private' }
BrkSlice >> codeAround: anExpression with: aBlock [

	(self mentionsSelf: anExpression) ifTrue: [ ^ nil ].
	variables := Set new.
	wanted := self variablesOf: anExpression.
	kept := OrderedCollection new.
	self statementsBefore reverseDo: [ :each | (self isNeeded: each) ifTrue: [ (self keep: each) ifFalse: [ ^ nil ] ] ].
	wanted ifNotEmpty: [ ^ nil ].
	^ String streamContents: [ :stream |
			  variables ifNotEmpty: [
					  stream nextPut: $|.
					  variables asArray sort do: [ :each |
							  stream
								  space;
								  nextPutAll: each ].
					  stream
						  nextPutAll: ' |';
						  lf ].
			  kept do: [ :each |
					  stream
						  nextPutAll: each formattedCode withUnixLineEndings trimBoth;
						  nextPut: $.;
						  lf ].
			  stream nextPutAll: (aBlock value: (self codeOf: anExpression)) ]
]

{ #category : 'accessing' }
BrkSlice >> codeHandling: anExceptionName [
	"The message fails on purpose, and the user handles that."

	^ self codeAround: self expression with: [ :text |
			  'self assert: ([ {1}. false ] on: {2} do: [ :error | error return: true ])' format: {
					  text.
					  anExceptionName } ]
]

{ #category : 'private' }
BrkSlice >> codeOf: aNode [

	| code |
	code := aNode formattedCode withUnixLineEndings trimBoth.
	^ (aNode hasParentheses and: [ code beginsWith: '(' ]) ifTrue: [ code allButFirst allButLast ] ifFalse: [ code ]
]

{ #category : 'private' }
BrkSlice >> expression [
	"The biggest one around the message, up to a block or to a use of self."

	| current |
	current := node.
	[
		| parent |
		parent := current parent.
		parent isNotNil and: [ (parent isMessage or: [ parent isCascade ]) and: [ (self mentionsSelf: parent) not ] ] ] whileTrue: [
		current := current parent ].
	^ current
]

{ #category : 'private' }
BrkSlice >> isNeeded: aStatement [
	"A variable can also change by a message that it gets."

	| root |
	root := aStatement.
	aStatement isAssignment ifTrue: [ root := aStatement variable ].
	[ root isMessage or: [ root isCascade ] ] whileTrue: [ root := root receiver ].
	^ root isVariable and: [ (wanted includes: root name asString) or: [ variables includes: root name asString ] ]
]

{ #category : 'private' }
BrkSlice >> keep: aStatement [
	"False when the snippet cannot be made."

	(self mentionsSelf: aStatement) ifTrue: [ ^ aStatement isAssignment not ].
	kept addFirst: aStatement.
	variables addAll: (self variablesOf: aStatement).
	aStatement isAssignment ifTrue: [
			wanted remove: aStatement variable name asString ifAbsent: [ ].
			variables add: aStatement variable name asString.
			wanted addAll: (self variablesOf: aStatement value).
			^ true ].
	wanted addAll: (self variablesOf: aStatement).
	^ true
]

{ #category : 'private' }
BrkSlice >> mentionsSelf: aNode [

	^ (self namesIn: aNode) includesAny: #( 'self' 'super' 'thisContext' )
]

{ #category : 'private' }
BrkSlice >> namesIn: aNode [

	^ ((self nodesIn: aNode) select: [ :each | each isVariable ]) collect: [ :each | each name asString ] as: Set
]

{ #category : 'private' }
BrkSlice >> nodesIn: aNode [

	| nodes |
	nodes := OrderedCollection new.
	aNode nodesDo: [ :each | nodes add: each ].
	^ nodes
]

{ #category : 'initialization' }
BrkSlice >> setNode: aNode statements: aCollection [
	"The statements are all those that run before the end of the method, in their order."

	node := aNode.
	statements := aCollection
]

{ #category : 'private' }
BrkSlice >> statementsBefore [

	| index |
	index := statements findFirst: [ :each | each == node or: [ (self nodesIn: each) includes: node ] ].
	^ statements first: (index - 1 max: 0)
]

{ #category : 'private' }
BrkSlice >> variablesOf: aNode [
	"Without the arguments and variables of blocks inside the node, and without classes."

	| own |
	own := Set new.
	(self nodesIn: aNode) do: [ :each |
			each isBlock ifTrue: [ own addAll: (each arguments collect: [ :argument | argument name asString ]) ].
			each isSequence ifTrue: [ own addAll: (each temporaries collect: [ :temporary | temporary name asString ]) ] ].
	^ (self namesIn: aNode) select: [ :each |
		  each first isUppercase not and: [ (own includes: each) not and: [ (#( 'nil' 'true' 'false' ) includes: each) not ] ] ]
]
