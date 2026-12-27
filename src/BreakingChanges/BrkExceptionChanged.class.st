"
A method signals another exception than before. A user who catches the old one no longer catches it.
"
Class {
	#name : 'BrkExceptionChanged',
	#superclass : 'BrkMethodBreak',
	#instVars : [
		'oldException',
		'newExceptions'
	],
	#category : 'BreakingChanges-Breaks',
	#package : 'BreakingChanges',
	#tag : 'Breaks'
}

{ #category : 'proofs' }
BrkExceptionChanged >> acceptsMessage: aString [

	^ newExceptions anySatisfy: [ :each | aString includesSubstring: each ]
]

{ #category : 'converting' }
BrkExceptionChanged >> asJSON [

	^ super asJSON
		  at: 'exception' put: oldException asString;
		  yourself
]

{ #category : 'proofs' }
BrkExceptionChanged >> callsFrom: aSnippetFinder [

	^ aSnippetFinder snippetsHandling: oldException sending: self selector
]

{ #category : 'initialization' }
BrkExceptionChanged >> exception: aClassName newExceptions: aCollection [

	oldException := aClassName.
	newExceptions := aCollection
]

{ #category : 'explaining' }
BrkExceptionChanged >> explains: aTestResult [

	^ (self acceptsMessage: aTestResult message) and: [ self isIn: aTestResult stack ]
]

{ #category : 'accessing' }
BrkExceptionChanged >> kind [

	^ 'exception-changed'
]

{ #category : 'accessing' }
BrkExceptionChanged >> sentence [

	^ '`{1}` no longer signals `{2}`. It signals {3}' format: {
			  method name.
			  oldException.
			  (', ' join: (newExceptions collect: [ :each | '`{1}`' format: { each } ])) }
]
