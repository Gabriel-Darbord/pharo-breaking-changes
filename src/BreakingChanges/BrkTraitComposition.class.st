"
I am the traits of one side of a class, read from the text in its Tonel file. A class gets all methods of a trait, except those that `-` leaves out. It gets some of them under a second name with `@`.

	(BrkTraitComposition from: 'TCount + (TReset - {#reset})') traitNames ""#( TCount TReset )""
"
Class {
	#name : 'BrkTraitComposition',
	#superclass : 'Object',
	#instVars : [
		'uses'
	],
	#category : 'BreakingChanges-Model',
	#package : 'BreakingChanges',
	#tag : 'Model'
}

{ #category : 'instance creation' }
BrkTraitComposition class >> from: aString [

	^ self new readFrom: aString
]

{ #category : 'instance creation' }
BrkTraitComposition class >> of: traitNames [
	"All the methods of these traits."

	^ self new setUses: (traitNames collect: [ :each | BrkTraitUse of: each ])
]

{ #category : 'reading' }
BrkTraitComposition >> aliasesIn: aNode [
	"`{ #newName -> #nameInTheTrait }`"

	^ aNode allChildren
		  select: [ :each |
			  each isMessage and: [ each selector = #'->' and: [ each receiver isLiteralNode and: [ each arguments first isLiteralNode ] ] ] ]
		  thenCollect: [ :each | each receiver value asSymbol -> each arguments first value asSymbol ]
]

{ #category : 'initialization' }
BrkTraitComposition >> initialize [

	super initialize.
	uses := #(  )
]

{ #category : 'testing' }
BrkTraitComposition >> isEmpty [

	^ uses isEmpty
]

{ #category : 'initialization' }
BrkTraitComposition >> readFrom: aString [

	aString isEmptyOrNil ifTrue: [ ^ self ].
	self setUses: (self usesIn: (OCParser parseFaultyExpression: aString))
]

{ #category : 'reading' }
BrkTraitComposition >> selectorsIn: aNode [
	"`#foo`, `#( foo bar )` or `{ #foo. #bar }`"

	aNode isLiteralArray ifTrue: [ ^ aNode value collect: [ :each | each asSymbol ] ].
	aNode isLiteralNode ifTrue: [ ^ { aNode value asSymbol } ].
	^ aNode children flatCollect: [ :each | self selectorsIn: each ] as: Array
]

{ #category : 'initialization' }
BrkTraitComposition >> setUses: aCollection [

	uses := aCollection
]

{ #category : 'accessing' }
BrkTraitComposition >> traitNames [

	^ uses collect: [ :each | each traitName ] as: Array
]

{ #category : 'accessing' }
BrkTraitComposition >> uses [

	^ uses
]

{ #category : 'reading' }
BrkTraitComposition >> usesIn: aNode [
	"A message that I do not know, such as `withPrecedenceOf:`, changes nothing about the names."

	| left |
	aNode isVariable ifTrue: [
			^ aNode name first isUppercase
				  ifTrue: [ { (BrkTraitUse of: aNode name) } ]
				  ifFalse: [ #(  ) ] ].
	aNode isMessage ifFalse: [ ^ aNode children flatCollect: [ :each | self usesIn: each ] as: Array ].
	left := self usesIn: aNode receiver.
	aNode selector = #+ ifTrue: [ ^ left , (self usesIn: aNode arguments first) ].
	aNode selector = #- ifTrue: [ ^ left collect: [ :each | each without: (self selectorsIn: aNode arguments first) ] ].
	aNode selector = #@ ifTrue: [ ^ left collect: [ :each | each withAliases: (self aliasesIn: aNode arguments first) ] ].
	^ left
]
