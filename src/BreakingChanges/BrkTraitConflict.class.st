"
A class still uses traits that give it a method, but now two of them have code for it. Pharo then writes a method in the class that only signals an error.

The class can leave out one of the two methods, or write the method itself. Then I do not exist.

	'Counter uses: TCount + TClock, which both have the method reset'

"
Class {
	#name : 'BrkTraitConflict',
	#superclass : 'BrkMethodRemoved',
	#category : 'BreakingChanges-Breaks',
	#package : 'BreakingChanges',
	#tag : 'Breaks'
}

{ #category : 'proofs' }
BrkTraitConflict >> acceptsMessage: aString [

	^ aString includesSubstring: 'resolve a conflict between multiple traits'
]

{ #category : 'explaining' }
BrkTraitConflict >> explains: aTestResult [
	"The method with the error is the one of the class that ran, so its name is on the stack."

	^ (self acceptsMessage: aTestResult message) and: [ aTestResult stack anySatisfy: [ :each | self isNameOfMethod: each ] ]
]

{ #category : 'private' }
BrkTraitConflict >> isNameOfMethod: aString [
	"`Counter>>#reset`, or `Counter class>>#zero`."

	| parts |
	parts := '>>#' split: aString.
	^ parts last = self selector asString and: [
		  (parts first endsWith: ' class') = self isClassSide and: [ self isReceiver: (parts first withoutSuffix: ' class') ] ]
]

{ #category : 'accessing' }
BrkTraitConflict >> kind [

	^ 'trait-conflict'
]

{ #category : 'proofs' }
BrkTraitConflict >> questions [

	^ { (BrkSnippet question: ('self assert: (({1} lookupSelector: {2}) markerOrNil = #traitConflict) not' format: {
				    (self isClassSide
					     ifTrue: [ self classExpression , ' class' ]
					     ifFalse: [ self classExpression ]).
				    self selector printString })) }
]

{ #category : 'accessing' }
BrkTraitConflict >> sentence [

	| traits |
	traits := newMethod conflictingTraits collect: [ :each | '`{1}`' format: { each } ].
	^ '`{1}` now only signals an error, because the traits {2} each have a method of that name' format: {
			  method name.
			  (' and ' join: traits) }
]
