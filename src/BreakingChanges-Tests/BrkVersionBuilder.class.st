"
I make a small version in memory, so that a test shows the code that it compares.

	BrkVersionBuilder new
		class: #Counter superclass: #Object slots: #( count );
		method: 'count ^ count' in: #Counter;
		version
"
Class {
	#name : 'BrkVersionBuilder',
	#superclass : 'Object',
	#instVars : [
		'version',
		'packageName'
	],
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'building' }
BrkVersionBuilder >> class: aClassName [

	self class: aClassName superclass: #Object
]

{ #category : 'building' }
BrkVersionBuilder >> class: aClassName superclass: aSuperclassName [

	self class: aClassName superclass: aSuperclassName slots: #(  )
]

{ #category : 'building' }
BrkVersionBuilder >> class: aClassName superclass: aSuperclassName slots: slotNames [

	self class: aClassName superclass: aSuperclassName with: [ :definition | definition instVarNames: slotNames ]
]

{ #category : 'building' }
BrkVersionBuilder >> class: aClassName superclass: aSuperclassName slots: slotNames variables: variableNames pools: poolNames traits: aString [

	version
		addDefinition: (MCClassDefinition
				 name: aClassName
				 superclassName: aSuperclassName
				 traitComposition: aString
				 classTraitComposition: ''
				 category: packageName
				 instVarNames: slotNames
				 classVarNames: variableNames
				 poolDictionaryNames: poolNames
				 classInstVarNames: #(  )
				 type: #normal
				 comment: ''
				 commentStamp: '')
		in: packageName
]

{ #category : 'building' }
BrkVersionBuilder >> class: aClassName superclass: aSuperclassName traits: aString [

	self class: aClassName superclass: aSuperclassName with: [ :definition | definition traitComposition: aString ]
]

{ #category : 'building' }
BrkVersionBuilder >> class: aClassName superclass: aSuperclassName with: aBlock [
	"The block gets the definition of Monticello, to say more about the class."

	| definition |
	definition := MCClassDefinition named: aClassName.
	definition
		superclassName: aSuperclassName;
		category: packageName;
		packageName: packageName;
		comment: ''.
	aBlock value: definition.
	version addDefinition: definition in: packageName
]

{ #category : 'building' }
BrkVersionBuilder >> classMethod: aSource in: aClassName [

	self
		method: aSource
		in: aClassName
		classSide: true
		protocol: 'instance creation'
]

{ #category : 'initialization' }
BrkVersionBuilder >> initialize [

	super initialize.
	version := BrkVersion new.
	packageName := 'Counter'
]

{ #category : 'building' }
BrkVersionBuilder >> method: aSource in: aClassName [

	self method: aSource in: aClassName protocol: 'accessing'
]

{ #category : 'private' }
BrkVersionBuilder >> method: aSource in: aClassName classSide: aBoolean protocol: aProtocolName [

	version
		addDefinition: (MCMethodDefinition
				 className: aClassName
				 classIsMeta: aBoolean
				 selector: (OCParser parseFaultyMethod: aSource) selector
				 category: aProtocolName
				 timeStamp: ''
				 source: aSource)
		in: packageName
]

{ #category : 'building' }
BrkVersionBuilder >> method: aSource in: aClassName protocol: aProtocolName [

	self
		method: aSource
		in: aClassName
		classSide: false
		protocol: aProtocolName
]

{ #category : 'accessing' }
BrkVersionBuilder >> package: aString [
	"The package of what comes next."

	packageName := aString
]

{ #category : 'building' }
BrkVersionBuilder >> trait: aName [

	| definition |
	definition := MCTraitDefinition named: aName.
	definition
		category: packageName;
		packageName: packageName;
		comment: ''.
	version addDefinition: definition in: packageName
]

{ #category : 'accessing' }
BrkVersionBuilder >> version [

	^ version
]
