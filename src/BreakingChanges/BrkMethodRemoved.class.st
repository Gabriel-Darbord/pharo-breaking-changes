"
Objects no longer understand a message. The method is gone, or has another name or other arguments.
"
Class {
	#name : 'BrkMethodRemoved',
	#superclass : 'BrkMethodBreak',
	#category : 'BreakingChanges-Breaks',
	#package : 'BreakingChanges',
	#tag : 'Breaks'
}

{ #category : 'proofs' }
BrkMethodRemoved >> acceptsMessage: aString [
	"`Instance of Counter class did not understand #new:`. Another class can miss a message of the same name."

	| parts |
	parts := aString substrings: ' '.
	^ (aString includesSubstring: 'did not understand #' , self selector) and: [
			  parts last = ('#' , self selector) and: [
				  (parts includes: 'class') = self isClassSide and: [ self isReceiver: (parts at: 3 ifAbsent: [ '' ]) ] ] ]
]

{ #category : 'private' }
BrkMethodRemoved >> answersEverything [

	^ newClass isNotNil and: [ (newClass lookup: #doesNotUnderstand: classSide: self isClassSide) isNotNil ]
]

{ #category : 'proofs' }
BrkMethodRemoved >> callsFrom: aSnippetFinder [
	"A method that only reads or writes slots can be called without knowing the project."

	| snippets |
	snippets := (super callsFrom: aSnippetFinder) asOrderedCollection.
	(method isHarmlessToCall and: [ oldClass isTrait not and: [ newClass name = oldClass name ] ]) ifTrue: [
			snippets add: (BrkSnippet
					 code: (aSnippetFinder callOf: method on: self receiverExpression)
					 origin: 'a call that only reads or writes a variable') ].
	^ snippets
]

{ #category : 'proofs' }
BrkMethodRemoved >> classExpression [
	"A trait has no instances: ask a class that uses it."

	^ oldClass isTrait
		  ifTrue: [ (comparison userOfTrait: oldClass name) ifNil: [ super classExpression ] ifNotNil: [ :user | user name asString ] ]
		  ifFalse: [ super classExpression ]
]

{ #category : 'explaining' }
BrkMethodRemoved >> explains: aTestResult [

	^ aTestResult selector = self selector asString and: [ self isReceiverOf: aTestResult ]
]

{ #category : 'accessing' }
BrkMethodRemoved >> kind [

	^ 'method-removed'
]

{ #category : 'proofs' }
BrkMethodRemoved >> questions [
	"A class that answers messages it has no method for cannot be asked: only a call shows what it does."

	^ self answersEverything
		  ifTrue: [ #(  ) ]
		  ifFalse: [
				  { (BrkSnippet question: ('self assert: ({1}{2} canUnderstand: {3})' format: {
							    self classExpression.
							    (self isClassSide
								     ifTrue: [ ' class' ]
								     ifFalse: [ '' ]).
							    self selector printString })) } ]
]

{ #category : 'accessing' }
BrkMethodRemoved >> sentence [

	^ '`{1}` is gone' format: { method name }
]
