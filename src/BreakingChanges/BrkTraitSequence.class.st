"
I am a sum of traits. I give the first method that has code. When several traits have one, that is a conflict, and the class gets a method that signals an error. With `withPrecedenceOf:`, one trait goes before the others, and its methods are no conflict.

	(BrkTraitComposition from: 'TCount + TClock') traitNames ""#( TCount TClock )""

"
Class {
	#name : 'BrkTraitSequence',
	#superclass : 'BrkTraitComposition',
	#instVars : [
		'members',
		'preferred'
	],
	#category : 'BreakingChanges-Model',
	#package : 'BreakingChanges',
	#tag : 'Model'
}

{ #category : 'instance creation' }
BrkTraitSequence class >> members: compositions [

	^ self members: compositions preferred: BrkTraitComposition new
]

{ #category : 'instance creation' }
BrkTraitSequence class >> members: compositions preferred: aComposition [

	^ self new setMembers: compositions preferred: aComposition
]

{ #category : 'composing' }
BrkTraitSequence >> + aComposition [
	"The trait that goes first stays the first."

	^ self class members: members , aComposition members preferred: preferred
]

{ #category : 'accessing' }
BrkTraitSequence >> aliasNames [

	^ members flatCollect: [ :each | each aliasNames ] as: Array
]

{ #category : 'methods' }
BrkTraitSequence >> conflictsNamed: aSelector from: aBlock [
	"The same method can come twice, through two traits that use a third one. That is no conflict."

	| written different |
	(self writtenIn: preferred named: aSelector from: aBlock) ifNotEmpty: [ ^ #(  ) ].
	written := self writtenIn: self named: aSelector from: aBlock.
	different := written select: [ :each | (written detect: [ :other | other originName = each originName ]) == each ].
	^ different size > 1
		  ifTrue: [ different ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'accessing' }
BrkTraitSequence >> members [

	^ members
]

{ #category : 'methods' }
BrkTraitSequence >> methodNamed: aSelector from: aBlock [
	"One with code goes before one that only asks for a method. Then the first one is taken."

	| found |
	found := members collect: [ :each | each methodNamed: aSelector from: aBlock ] thenReject: [ :each | each isNil ].
	(preferred methodNamed: aSelector from: aBlock) ifNotNil: [ :method | found := { method } , found ].
	found ifEmpty: [ ^ nil ].
	^ found detect: [ :each | each isRequired not ] ifNone: [ found first ]
]

{ #category : 'accessing' }
BrkTraitSequence >> onClassSide [

	^ self class members: (members collect: [ :each | each onClassSide ]) preferred: preferred onClassSide
]

{ #category : 'methods' }
BrkTraitSequence >> ownMethodsNamed: aSelector from: aBlock [

	^ members flatCollect: [ :each | each ownMethodsNamed: aSelector from: aBlock ] as: Array
]

{ #category : 'initialization' }
BrkTraitSequence >> setMembers: compositions preferred: aComposition [

	members := compositions.
	preferred := aComposition
]

{ #category : 'accessing' }
BrkTraitSequence >> traitNames [

	^ members flatCollect: [ :each | each traitNames ] as: Array
]

{ #category : 'private' }
BrkTraitSequence >> writtenIn: aComposition named: aSelector from: aBlock [

	^ (aComposition ownMethodsNamed: aSelector from: aBlock) reject: [ :each | each isRequired ]
]
