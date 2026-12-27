"
A method did something, and now each subclass must write it. Or a new method that each subclass must write came into a class that users can inherit from.
"
Class {
	#name : 'BrkMethodAbstract',
	#superclass : 'BrkMethodBreak',
	#category : 'BreakingChanges-Breaks',
	#package : 'BreakingChanges',
	#tag : 'Breaks'
}

{ #category : 'proofs' }
BrkMethodAbstract >> acceptsMessage: aString [

	^ (aString includesSubstring: 'subclass') or: [ aString includesSubstring: 'ShouldNotImplement' ]
]

{ #category : 'proofs' }
BrkMethodAbstract >> callsFrom: aSnippetFinder [

	^ (self isNewMethod not and: [ method isHarmlessToCall and: [ self isClassSide not ] ])
		  ifTrue: [
				  { (BrkSnippet
					   code: (aSnippetFinder callOf: method on: self classExpression , ' newAnonymousSubclass basicNew')
					   origin: 'a subclass of a user, which does not write this method') } ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'explaining' }
BrkMethodAbstract >> explains: aTestResult [

	^ self does: aTestResult message sayThatNobodyWrote: method
]

{ #category : 'testing' }
BrkMethodAbstract >> isNamedInMessages [
	"I call only a subclass of my own class, which has no name."

	^ true
]

{ #category : 'testing' }
BrkMethodAbstract >> isNewMethod [

	^ method == newMethod
]

{ #category : 'accessing' }
BrkMethodAbstract >> kind [

	^ 'method-abstract'
]

{ #category : 'accessing' }
BrkMethodAbstract >> sentence [

	^ (self isNewMethod
		   ifTrue: [ 'Each subclass must now write the new method `{1}`' ]
		   ifFalse: [ 'Each subclass must now write the method `{1}`, which had code' ]) format: { method name }
]
