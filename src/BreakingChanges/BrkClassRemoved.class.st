"
A class or a trait is gone, or has another name. When it has another name, my replacement is the new one.
"
Class {
	#name : 'BrkClassRemoved',
	#superclass : 'BrkClassBreak',
	#category : 'BreakingChanges-Breaks',
	#package : 'BreakingChanges',
	#tag : 'Breaks'
}

{ #category : 'explaining' }
BrkClassRemoved >> explains: aTestResult [

	^ (self isNamedIn: aTestResult message) and: [ aTestResult message includesSubstring: 'ndeclared' ]
]

{ #category : 'explaining' }
BrkClassRemoved >> isNamedIn: aString [
	"As a whole word, since one name can be a part of another."

	^ (aString substrings: ' .:;,()#''>-') includes: oldClass name
]

{ #category : 'accessing' }
BrkClassRemoved >> kind [

	^ 'class-removed'
]

{ #category : 'private' }
BrkClassRemoved >> noun [

	^ oldClass isTrait
		  ifTrue: [ 'trait' ]
		  ifFalse: [ 'class' ]
]

{ #category : 'proofs' }
BrkClassRemoved >> questions [
	"To name a class that does not exist is an error by itself."

	^ { (BrkSnippet question: oldClass name , ' name' expecting: #( 'Undeclared' )) }
]

{ #category : 'accessing' }
BrkClassRemoved >> sentence [

	^ (newClass ifNil: [ 'The {1} `{2}` is gone' ] ifNotNil: [ 'The {1} `{2}` has the new name `{3}`' ]) format: {
			  self noun.
			  oldClass name.
			  (newClass ifNotNil: [ newClass name ]) }
]
