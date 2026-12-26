"
I am one class or one trait of a version, read from its file. I am external when the version only adds methods to me, and defines me nowhere.

	(aVersion classNamed: 'Counter') lookup: #increment classSide: false
"
Class {
	#name : 'BrkClass',
	#superclass : 'Object',
	#instVars : [
		'name',
		'version',
		'superclassName',
		'packageName',
		'isTrait',
		'isExternal',
		'slots',
		'classSlots',
		'classVariables',
		'pools',
		'comment',
		'methods',
		'classMethods',
		'composition',
		'classComposition'
	],
	#category : 'BreakingChanges-Model',
	#package : 'BreakingChanges',
	#tag : 'Model'
}

{ #category : 'accessing' }
BrkClass >> addMethod: aMethod [

	(self methodsOnClassSide: aMethod isClassSide) at: aMethod selector put: aMethod
]

{ #category : 'accessing' }
BrkClass >> allClassSlots [
	"The variables of the class itself, which its class side methods see."

	^ self withSuperclasses
		  flatCollect: [ :each | each classSlots , (each allTraits flatCollect: [ :trait | trait classSlots ]) ]
		  as: Set
]

{ #category : 'accessing' }
BrkClass >> allClassVariables [

	^ self withSuperclasses flatCollect: [ :each | each classVariables ] as: Set
]

{ #category : 'accessing' }
BrkClass >> allPools [

	^ self withSuperclasses flatCollect: [ :each | each pools ] as: Set
]

{ #category : 'accessing' }
BrkClass >> allSelectorsOnClassSide: aBoolean [
	"Those of my own methods and those that my traits give me. My superclasses are not asked."

	^ (self methodsOnClassSide: aBoolean) keys asSet
		  addAll: (self traitSelectorsOnClassSide: aBoolean);
		  yourself
]

{ #category : 'accessing' }
BrkClass >> allSlots [

	^ self withSuperclasses flatCollect: [ :each | each slots , (each allTraits flatCollect: [ :trait | trait slots ]) ] as: Set
]

{ #category : 'accessing' }
BrkClass >> allSuperclassNames [
	"The last one is a class that the version does not define, such as Object."

	^ self withSuperclasses collect: [ :each | each superclassName ]
]

{ #category : 'accessing' }
BrkClass >> allSuperclasses [
	"Those that the version defines."

	^ self withSuperclasses allButFirst
]

{ #category : 'accessing' }
BrkClass >> allTraits [

	| found |
	found := OrderedCollection new.
	self traits do: [ :each |
			(version definedClassNamed: each) ifNotNil: [ :trait |
					found
						add: trait;
						addAll: trait allTraits ] ].
	^ found
]

{ #category : 'accessing' }
BrkClass >> classSlots [

	^ classSlots
]

{ #category : 'accessing' }
BrkClass >> classVariables [

	^ classVariables
]

{ #category : 'accessing' }
BrkClass >> comment [

	^ comment
]

{ #category : 'accessing' }
BrkClass >> compositionOnClassSide: aBoolean [

	^ aBoolean
		  ifTrue: [ classComposition ]
		  ifFalse: [ composition ]
]

{ #category : 'lookup' }
BrkClass >> conflictOf: aSelector among: associations [
	"The method that signals an error, when the traits have different methods of this name. The same method can also come twice, through two traits that use a third one. That is no conflict."

	| own |
	own := associations reject: [ :each | each key hasAlias: aSelector ].
	(own collect: [ :each | each value name ] as: Set) size < 2 ifTrue: [ ^ nil ].
	^ own first value conflictIn: self between: (own collect: [ :each | each key traitName ])
]

{ #category : 'lookup' }
BrkClass >> conflictsOnClassSide: aBoolean [
	"The methods that only signal an error, because my traits do not agree. A trait can also give me a conflict of its own."

	| selectors |
	selectors := (self traitSelectorsOnClassSide: aBoolean) reject: [ :each | (self methodsOnClassSide: aBoolean) includesKey: each ].
	^ selectors asArray sorted
		  collect: [ :each | self traitMethod: each classSide: aBoolean ]
		  thenSelect: [ :each | each isConflict ]
]

{ #category : 'testing' }
BrkClass >> inheritsFrom: aClassName [

	^ self allSuperclassNames includes: aClassName
]

{ #category : 'initialization' }
BrkClass >> initialize [

	super initialize.
	isTrait := false.
	isExternal := true.
	slots := #(  ).
	classSlots := #(  ).
	classVariables := #(  ).
	pools := #(  ).
	composition := BrkTraitComposition new.
	classComposition := composition.
	comment := ''.
	methods := Dictionary new.
	classMethods := Dictionary new
]

{ #category : 'testing' }
BrkClass >> isExternal [

	^ isExternal
]

{ #category : 'testing' }
BrkClass >> isTestClass [
	"The last superclass can come from another project. This image may know it. Else only its name can tell."

	| last |
	(self inheritsFrom: #TestCase) ifTrue: [ ^ true ].
	last := self allSuperclassNames last ifNil: [ ^ false ].
	^ (self class environment classNamed: last)
		  ifNil: [ (last endsWith: 'TestCase') or: [ last endsWith: 'Test' ] ]
		  ifNotNil: [ :class | class includesBehavior: TestCase ]
]

{ #category : 'testing' }
BrkClass >> isTrait [

	^ isTrait
]

{ #category : 'lookup' }
BrkClass >> localMethod: aSelector classSide: aBoolean [

	^ (self methodsOnClassSide: aBoolean) at: aSelector ifAbsent: [ nil ]
]

{ #category : 'lookup' }
BrkClass >> lookup: aSelector classSide: aBoolean [
	"The method that an instance of me runs, as far as the version defines it, or nil."

	self withSuperclasses do: [ :each |
			(each localMethod: aSelector classSide: aBoolean) ifNotNil: [ :method | ^ method ].
			(each traitMethod: aSelector classSide: aBoolean) ifNotNil: [ :method | ^ method ] ].
	^ nil
]

{ #category : 'lookup' }
BrkClass >> methodOf: aTraitUse named: aSelector classSide: aBoolean [

	^ (aTraitUse originalOf: aSelector) ifNotNil: [ :original |
		  (version definedClassNamed: aTraitUse traitName) ifNotNil: [ :trait | trait lookup: original classSide: aBoolean ] ]
]

{ #category : 'accessing' }
BrkClass >> methods [
	"The methods of both sides."

	^ methods values , classMethods values
]

{ #category : 'accessing' }
BrkClass >> methodsOnClassSide: aBoolean [

	^ aBoolean
		  ifTrue: [ classMethods ]
		  ifFalse: [ methods ]
]

{ #category : 'accessing' }
BrkClass >> name [

	^ name
]

{ #category : 'accessing' }
BrkClass >> packageName [

	^ packageName
]

{ #category : 'accessing' }
BrkClass >> pools [

	^ pools
]

{ #category : 'printing' }
BrkClass >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: name;
		nextPut: $)
]

{ #category : 'initialization' }
BrkClass >> readDefinition: aClassDefinition in: aPackageName [

	isExternal := false.
	packageName := aPackageName.
	isTrait := aClassDefinition isTraitDefinition.
	superclassName := aClassDefinition superclassName ifNotNil: [ :superName | superName asSymbol ].
	slots := self variableNamesIn: aClassDefinition instVarNames.
	classSlots := self variableNamesIn: aClassDefinition classInstVarNames.
	classVariables := self variableNamesIn: aClassDefinition classVarNames.
	pools := aClassDefinition poolDictionaries collect: [ :each | each asSymbol ].
	self readTraitsOf: aClassDefinition.
	comment := aClassDefinition comment asString
]

{ #category : 'initialization' }
BrkClass >> readTraitsOf: aClassDefinition [
	"A file need not say what the class side gets: it is the class side of each trait."

	composition := BrkTraitComposition from: aClassDefinition traitCompositionString.
	classComposition := BrkTraitComposition from: aClassDefinition classTraitCompositionString.
	classComposition isEmpty ifTrue: [ classComposition := BrkTraitComposition of: composition traitNames ]
]

{ #category : 'initialization' }
BrkClass >> setName: aSymbol version: aVersion [

	name := aSymbol.
	version := aVersion
]

{ #category : 'accessing' }
BrkClass >> slots [

	^ slots
]

{ #category : 'accessing' }
BrkClass >> superclass [
	"Nil when the version does not define it."

	^ superclassName ifNotNil: [ version definedClassNamed: superclassName ]
]

{ #category : 'accessing' }
BrkClass >> superclassName [

	^ superclassName
]

{ #category : 'lookup' }
BrkClass >> traitMethod: aSelector classSide: aBoolean [
	"The method that I get from my traits, chosen as Pharo does, or nil. A method with code goes before one that only asks for it."

	| found written |
	found := (self compositionOnClassSide: aBoolean) uses
		         collect: [ :each | each -> (self methodOf: each named: aSelector classSide: aBoolean) ]
		         thenReject: [ :each | each value isNil ].
	found ifEmpty: [ ^ nil ].
	written := found reject: [ :each | each value isRequired ].
	written ifEmpty: [ ^ found first value ].
	^ written
		  detect: [ :each | each key isPreferred ]
		  ifFound: [ :each | each value ]
		  ifNone: [ (self conflictOf: aSelector among: written) ifNil: [ written first value ] ]
]

{ #category : 'accessing' }
BrkClass >> traitSelectorsOnClassSide: aBoolean [

	| selectors |
	selectors := Set new.
	(self compositionOnClassSide: aBoolean) uses do: [ :each |
			selectors addAll: each aliasNames.
			(version definedClassNamed: each traitName) ifNotNil: [ :trait | selectors addAll: (trait allSelectorsOnClassSide: aBoolean) ] ].
	^ selectors select: [ :each | (self traitMethod: each classSide: aBoolean) isNotNil ]
]

{ #category : 'accessing' }
BrkClass >> traits [

	^ composition traitNames
]

{ #category : 'private' }
BrkClass >> variableNamesIn: aCollection [
	"A slot can have a definition, such as `#title => ObservableSlot`."

	^ aCollection asArray collect: [ :each | ((each asString copyUpTo: Character space) copyWithoutAll: '#:') asSymbol ]
]

{ #category : 'accessing' }
BrkClass >> version [

	^ version
]

{ #category : 'accessing' }
BrkClass >> withSuperclasses [
	"From me up, as far as the version defines the classes."

	| chain current |
	chain := OrderedCollection new.
	current := self.
	[ current isNil or: [ chain includes: current ] ] whileFalse: [
			chain add: current.
			current := current superclass ].
	^ chain
]
