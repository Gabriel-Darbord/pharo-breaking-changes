"
A class became a trait, or a trait became a class. A trait has no instances, and a class cannot be used as a trait.
"
Class {
	#name : 'BrkTypeChanged',
	#superclass : 'BrkClassBreak',
	#category : 'BreakingChanges-Breaks',
	#package : 'BreakingChanges',
	#tag : 'Breaks'
}

{ #category : 'accessing' }
BrkTypeChanged >> kind [

	^ 'type-changed'
]

{ #category : 'proofs' }
BrkTypeChanged >> questions [
	"A user makes objects of a class, and gives a trait to a class."

	^ { (oldClass isTrait
		   ifTrue: [
				   BrkSnippet
					   question:
					   ('Object << #ClassOfAUser traits: { {1} }; package: ''PackageOfAUser''; install' copyReplaceAll: '{1}' with: oldClass name)
					   expecting: #( 'should be traits' ) ]
		   ifFalse: [ BrkSnippet question: oldClass name , ' basicNew' expecting: #( 'Traits should not be instantiated' ) ]) }
]

{ #category : 'accessing' }
BrkTypeChanged >> sentence [

	^ (oldClass isTrait
		   ifTrue: [ 'The trait `{1}` is now a class' ]
		   ifFalse: [ 'The class `{1}` is now a trait' ]) format: { oldClass name }
]
