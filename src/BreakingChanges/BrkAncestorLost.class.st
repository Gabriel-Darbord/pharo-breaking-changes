"
A class no longer inherits from another class, or no longer uses a trait. Its instances lose the methods that came from there, and `isKindOf:` and `on:do:` answer something else.
"
Class {
	#name : 'BrkAncestorLost',
	#superclass : 'BrkClassBreak',
	#instVars : [
		'ancestorName',
		'lostMethods'
	],
	#category : 'BreakingChanges-Breaks',
	#package : 'BreakingChanges',
	#tag : 'Breaks'
}

{ #category : 'initialization' }
BrkAncestorLost >> ancestorName: aSymbol lostMethods: aCollection [

	ancestorName := aSymbol.
	lostMethods := aCollection
]

{ #category : 'converting' }
BrkAncestorLost >> asJSON [

	^ super asJSON
		  at: 'ancestor' put: ancestorName asString;
		  at: 'lost' put: (lostMethods collect: [ :each | each selector asString ] as: Array);
		  yourself
]

{ #category : 'explaining' }
BrkAncestorLost >> explains: aTestResult [

	^ aTestResult selector isNotNil and: [
			  (self isReceiver: (aTestResult receiver copyReplaceAll: ' class' with: '')) and: [
				  lostMethods anySatisfy: [ :each | each selector = aTestResult selector ] ] ]
]

{ #category : 'private' }
BrkAncestorLost >> isTraitLost [

	^ (oldClass allTraits collect: [ :each | each name ]) includes: ancestorName
]

{ #category : 'accessing' }
BrkAncestorLost >> kind [

	^ 'ancestor-lost'
]

{ #category : 'accessing' }
BrkAncestorLost >> lostMethods [

	^ lostMethods
]

{ #category : 'proofs' }
BrkAncestorLost >> questions [
	"A class can lose a trait and keep its methods. Then nobody sees it."

	| questions |
	questions := lostMethods
		             collect: [ :each |
				             BrkSnippet question: ('self assert: ({1}{2} canUnderstand: {3})' format: {
							              self classExpression.
							              (each isClassSide
								               ifTrue: [ ' class' ]
								               ifFalse: [ '' ]).
							              each selector printString }) ]
		             as: OrderedCollection.
	self isTraitLost ifFalse: [
			questions add: (BrkSnippet question: ('self assert: ({1} inheritsFrom: {2})' format: {
							  self classExpression.
							  ancestorName })) ].
	^ questions
]

{ #category : 'accessing' }
BrkAncestorLost >> sentence [

	^ '`{1}` no longer inherits from `{2}`{3}' format: {
			  oldClass name.
			  ancestorName.
			  (lostMethods ifEmpty: [ '' ] ifNotEmpty: [ ', and loses {1} of its methods' format: { lostMethods size } ]) }
]
