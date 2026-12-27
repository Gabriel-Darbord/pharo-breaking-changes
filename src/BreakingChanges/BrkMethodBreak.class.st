"
I am a break about one method. My new method is nil when the method is gone.
"
Class {
	#name : 'BrkMethodBreak',
	#superclass : 'BrkClassBreak',
	#instVars : [
		'method',
		'newMethod'
	],
	#category : 'BreakingChanges-Breaks',
	#package : 'BreakingChanges',
	#tag : 'Breaks'
}

{ #category : 'converting' }
BrkMethodBreak >> asJSON [

	^ super asJSON
		  at: 'side' put: (self isClassSide
				   ifTrue: [ 'class' ]
				   ifFalse: [ 'instance' ]);
		  at: 'selector' put: self selector asString;
		  yourself
]

{ #category : 'proofs' }
BrkMethodBreak >> callsFrom: aSnippetFinder [

	^ aSnippetFinder snippetsSending: self selector to: oldClass
]

{ #category : 'testing' }
BrkMethodBreak >> isClassSide [

	^ method isClassSide
]

{ #category : 'explaining' }
BrkMethodBreak >> isIn: aStack [
	"Whether one of these calls ran my new method, on an object of my class. Another class can have a method of the same name with the same error."

	^ aStack anySatisfy: [ :each |
			  each selector = self selector asString and: [
				  each isClassSide = self isClassSide and: [ (self isReceiver: each receiver) and: [ self isNewMethodOf: each writer ] ] ] ]
]

{ #category : 'testing' }
BrkMethodBreak >> isNamedInMessages [
	"Whether the text of my error is enough to know that it is about my class and my method."

	^ false
]

{ #category : 'private' }
BrkMethodBreak >> isNewMethodOf: aClassName [
	"The class can have the method from a trait. Then the file of the trait holds it."

	^ (comparison new classNamed: aClassName) ifNil: [ false ] ifNotNil: [ :class |
		  (class lookup: self selector classSide: self isClassSide) ifNil: [ false ] ifNotNil: [ :found | found name = newMethod name ] ]
]

{ #category : 'private' }
BrkMethodBreak >> isReceiverInNewVersion: aClassName [
	"A class that was no relative of mine before, and had its own method of this name, lost that one. This says nothing about my method."

	| class |
	class := comparison old definedClassNamed: aClassName.
	^ (class isNil or: [ (class lookup: self selector classSide: self isClassSide) isNil ]) and: [
		  super isReceiverInNewVersion: aClassName ]
]

{ #category : 'explaining' }
BrkMethodBreak >> isReceiverOf: aTestResult [
	"`Counter class` is the receiver of a class side method."

	^ (aTestResult receiver endsWith: ' class') = self isClassSide and: [
			  self isReceiver: (aTestResult receiver copyReplaceAll: ' class' with: '') ]
]

{ #category : 'proofs' }
BrkMethodBreak >> isShownBy: aSnippet [
	"My error can say nothing about the method. Then the call must be on the stack."

	^ (super isShownBy: aSnippet) and: [ aSnippet isQuestion or: [ self isNamedInMessages or: [ self isIn: aSnippet newRun stack ] ] ]
]

{ #category : 'accessing' }
BrkMethodBreak >> method [

	^ method
]

{ #category : 'initialization' }
BrkMethodBreak >> method: anOldMethod newMethod: aNewMethod [

	method := anOldMethod.
	newMethod := aNewMethod
]

{ #category : 'accessing' }
BrkMethodBreak >> newMethod [

	^ newMethod
]

{ #category : 'accessing' }
BrkMethodBreak >> packageName [

	^ method packageName
]

{ #category : 'proofs' }
BrkMethodBreak >> receiverExpression [

	^ self isClassSide
		  ifTrue: [ self classExpression ]
		  ifFalse: [ self classExpression , ' basicNew' ]
]

{ #category : 'accessing' }
BrkMethodBreak >> selector [

	^ method selector
]

{ #category : 'accessing' }
BrkMethodBreak >> subject [

	^ method name
]

{ #category : 'visibility' }
BrkMethodBreak >> visibilityIn: someRules [

	^ someRules visibilityOfMethod: method
]
