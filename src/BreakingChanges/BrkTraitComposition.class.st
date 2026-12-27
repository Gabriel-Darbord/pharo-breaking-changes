"
I am the traits of one side of a class, read from the text in its Tonel file. My subclasses are the parts of the text: one trait, a sum, and what `-` and `@` change. I am the composition without a trait.

I have the same form as the objects of Pharo, because the form decides which method the class gets. In `TCount + (TClock - {#reset})`, two methods of the same name are a conflict. In `TCount + TClock - {#reset}`, Pharo takes the method of the first trait and sees no conflict.

I know only names. Who asks me for a method gives a block that finds the method of a trait:

	(BrkTraitComposition from: 'TCount @ {#size->#count}')
		methodNamed: #size
		from: [ :traitName :selector | (version classNamed: traitName) lookup: selector classSide: false ]

"
Class {
	#name : 'BrkTraitComposition',
	#superclass : 'Object',
	#category : 'BreakingChanges-Model',
	#package : 'BreakingChanges',
	#tag : 'Model'
}

{ #category : 'private' }
BrkTraitComposition class >> aliasesIn: aNode [
	"`{ #newName -> #nameInTheTrait }`"

	^ aNode allChildren
		  select: [ :each |
			  each isMessage and: [ each selector = #'->' and: [ each receiver isLiteralNode and: [ each arguments first isLiteralNode ] ] ] ]
		  thenCollect: [ :each | each receiver value asSymbol -> each arguments first value asSymbol ]
]

{ #category : 'instance creation' }
BrkTraitComposition class >> from: aString [
	"The text of a Tonel file, such as `TCount + (TReset - {#reset})`, or nil."

	aString isEmptyOrNil ifTrue: [ ^ self new ].
	^ self read: (OCParser parseFaultyExpression: aString)
]

{ #category : 'private' }
BrkTraitComposition class >> read: aNode [

	aNode isVariable ifTrue: [
			^ aNode name first isUppercase
				  ifTrue: [ BrkTraitUse of: aNode name ]
				  ifFalse: [ self new ] ].
	aNode isMessage ifTrue: [ ^ self readMessage: aNode ].
	^ aNode children inject: self new into: [ :sum :each | sum + (self read: each) ]
]

{ #category : 'private' }
BrkTraitComposition class >> readMessage: aNode [
	"`TCount classTrait` stands for the trait. What changes slots does not change the methods, but Pharo sees no conflict in it."

	| composition argument |
	composition := self read: aNode receiver.
	aNode arguments ifEmpty: [ ^ composition ].
	argument := aNode arguments first.
	aNode selector = #+ ifTrue: [ ^ composition + (self read: argument) ].
	aNode selector = #- ifTrue: [ ^ composition without: (self selectorsIn: argument) ].
	aNode selector = #@ ifTrue: [ ^ composition withAliases: (self aliasesIn: argument) ].
	aNode selector = #withPrecedenceOf: ifTrue: [ ^ composition withPrecedenceOf: (self read: argument) ].
	^ composition without: #(  )
]

{ #category : 'private' }
BrkTraitComposition class >> selectorsIn: aNode [
	"`#foo`, `#( foo bar )` or `{ #foo. #bar }`"

	aNode isLiteralArray ifTrue: [ ^ aNode value collect: [ :each | each asSymbol ] ].
	aNode isLiteralNode ifTrue: [ ^ { aNode value asSymbol } ].
	^ aNode children flatCollect: [ :each | self selectorsIn: each ] as: Array
]

{ #category : 'composing' }
BrkTraitComposition >> + aComposition [

	^ BrkTraitSequence members: self members , aComposition members
]

{ #category : 'accessing' }
BrkTraitComposition >> aliasNames [
	"The second names that methods get."

	^ #(  )
]

{ #category : 'methods' }
BrkTraitComposition >> conflictsNamed: aSelector from: aBlock [
	"The methods with code that do not agree. Pharo looks for them only when the whole composition is a sum."

	^ #(  )
]

{ #category : 'testing' }
BrkTraitComposition >> isEmpty [

	^ self traitNames isEmpty
]

{ #category : 'accessing' }
BrkTraitComposition >> members [
	"The parts that a sum takes from me."

	^ #(  )
]

{ #category : 'methods' }
BrkTraitComposition >> methodNamed: aSelector from: aBlock [
	"The method that a class takes from me, as a `BrkTraitMethod`, or nil."

	^ nil
]

{ #category : 'accessing' }
BrkTraitComposition >> onClassSide [
	"What the class side gets when nobody wrote it: the class sides of the same traits, with all their methods."

	^ self
]

{ #category : 'methods' }
BrkTraitComposition >> ownMethodsNamed: aSelector from: aBlock [
	"What Pharo compares to find a conflict: the methods that my traits have under this name. It does not look at second names."

	^ #(  )
]

{ #category : 'accessing' }
BrkTraitComposition >> traitNames [

	^ #(  )
]

{ #category : 'composing' }
BrkTraitComposition >> withAliases: associations [
	"Each one goes from the new name to the name in the trait."

	^ BrkTraitAliases on: self aliases: associations asDictionary
]

{ #category : 'composing' }
BrkTraitComposition >> withPrecedenceOf: aComposition [

	^ BrkTraitSequence members: self members preferred: aComposition
]

{ #category : 'composing' }
BrkTraitComposition >> without: selectors [

	^ BrkTraitExclusion on: self excluded: selectors
]
