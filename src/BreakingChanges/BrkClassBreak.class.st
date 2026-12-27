"
I am a break about one class or trait. My new class is nil when the class is gone.
"
Class {
	#name : 'BrkClassBreak',
	#superclass : 'BrkBreak',
	#instVars : [
		'oldClass',
		'newClass'
	],
	#category : 'BreakingChanges-Breaks',
	#package : 'BreakingChanges',
	#tag : 'Breaks'
}

{ #category : 'converting' }
BrkClassBreak >> asJSON [

	^ super asJSON
		  at: 'class' put: oldClass name asString;
		  yourself
]

{ #category : 'proofs' }
BrkClassBreak >> classExpression [
	"Code that answers the class in both versions, also when it has another name in the new one."

	^ (newClass isNil or: [ newClass name = oldClass name ])
		  ifTrue: [ oldClass name asString ]
		  ifFalse: [
				  '(Smalltalk at: #{1} ifAbsent: [ Smalltalk at: #{2} ])' format: {
						  oldClass name.
						  newClass name } ]
]

{ #category : 'accessing' }
BrkClassBreak >> className [

	^ oldClass name
]

{ #category : 'explaining' }
BrkClassBreak >> does: aString sayThatNobodyWrote: aMethod [
	"`Bag had the subclass responsibility to implement #do:` and `#add: should not have been implemented in Point`"

	| words |
	(#( 'subclass responsibility' 'should not have been implemented' ) anySatisfy: [ :each | aString includesSubstring: each ])
		ifFalse: [ ^ false ].
	words := aString substrings: ' .,'.
	^ (words includes: '#' , aMethod selector) and: [
		  (words includes: 'class') = aMethod isClassSide and: [ words anySatisfy: [ :each | self isReceiver: each ] ] ]
]

{ #category : 'private' }
BrkClassBreak >> is: aClassName kindOf: aClass in: aVersion [

	| class |
	class := (aVersion definedClassNamed: aClassName) ifNil: [ ^ self isInPharo: aClassName kindOf: aClass ].
	^ (class withSuperclasses anySatisfy: [ :each |
		   each name = aClass name or: [ each allTraits anySatisfy: [ :trait | trait name = aClass name ] ] ]) or: [
		  self isInPharo: class allSuperclassNames last kindOf: aClass ]
]

{ #category : 'private' }
BrkClassBreak >> isInPharo: aClassName kindOf: aClass [
	"A version can add methods to a class of Pharo."

	| class |
	class := self class environment classNamed: (aClassName ifNil: [ ^ false ]).
	^ class isNotNil and: [ class withAllSuperclasses , class allTraits asArray anySatisfy: [ :each | each name = aClass name ] ]
]

{ #category : 'private' }
BrkClassBreak >> isReceiver: aClassName [
	"The class itself, one that inherits from it, or one that uses it as a trait. The new version can answer an object of a class that only it has."

	(aClassName = oldClass name or: [ newClass isNotNil and: [ aClassName = newClass name ] ]) ifTrue: [ ^ true ].
	^ (self is: aClassName kindOf: oldClass in: comparison old) or: [ self isReceiverInNewVersion: aClassName ]
]

{ #category : 'private' }
BrkClassBreak >> isReceiverInNewVersion: aClassName [

	^ newClass isNotNil and: [ self is: aClassName kindOf: newClass in: comparison new ]
]

{ #category : 'accessing' }
BrkClassBreak >> newClass [

	^ newClass
]

{ #category : 'accessing' }
BrkClassBreak >> oldClass [

	^ oldClass
]

{ #category : 'initialization' }
BrkClassBreak >> oldClass: anOldClass newClass: aNewClass [

	oldClass := anOldClass.
	newClass := aNewClass
]

{ #category : 'accessing' }
BrkClassBreak >> packageName [
	"The package of the piece that is gone."

	^ oldClass packageName
]

{ #category : 'proofs' }
BrkClassBreak >> questionsAbout: aMethod [
	"Whether objects still understand the message. A class above can answer it only to say that a subclass must write the method, and that is no help to a user. The code runs with nil as self, which understands assert: and not deny:."

	| receiver questions |
	receiver := aMethod isClassSide
		            ifTrue: [ self classExpression , ' class' ]
		            ifFalse: [ self classExpression ].
	questions := OrderedCollection with: 'self assert: ({1} canUnderstand: {2})'.
	aMethod hasCode ifTrue: [
		questions add: 'self assert: ((#( subclassResponsibility shouldNotImplement ) includes: ({1} lookupSelector: {2}) markerOrNil) not)' ].
	^ questions
		  collect: [ :each |
				  BrkSnippet question: (each format: {
							   receiver.
							   aMethod selector printString }) ]
		  as: Array
]

{ #category : 'accessing' }
BrkClassBreak >> subject [

	^ oldClass name asString
]

{ #category : 'visibility' }
BrkClassBreak >> visibilityIn: someRules [

	^ someRules visibilityOfClass: oldClass
]
