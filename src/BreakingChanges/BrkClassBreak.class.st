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

{ #category : 'private' }
BrkClassBreak >> isReceiver: aClassName [

	| class |
	(aClassName = oldClass name or: [ newClass isNotNil and: [ aClassName = newClass name ] ]) ifTrue: [ ^ true ].
	class := comparison old definedClassNamed: aClassName.
	class ifNil: [ class := self class environment classNamed: aClassName ].
	^ class isNotNil and: [
			  (class allSuperclasses anySatisfy: [ :each | each name = oldClass name ]) or: [
				  class allTraits anySatisfy: [ :each | each name = oldClass name ] ] ]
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

{ #category : 'accessing' }
BrkClassBreak >> subject [

	^ oldClass name asString
]

{ #category : 'visibility' }
BrkClassBreak >> visibilityIn: someRules [

	^ someRules visibilityOfClass: oldClass
]
