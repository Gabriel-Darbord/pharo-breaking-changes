"
I am one method of a version, read from its file. I am not compiled, so that two versions of the same method can be in one image.

	(BrkMethod class: 'Counter' source: 'increment ^ self add: 1' protocol: 'actions') sends ""a Set(#add:)""
"
Class {
	#name : 'BrkMethod',
	#superclass : 'Object',
	#instVars : [
		'className',
		'isClassSide',
		'selector',
		'protocol',
		'source',
		'packageName',
		'ast',
		'conflictingTraits',
		'originName'
	],
	#category : 'BreakingChanges-Model',
	#package : 'BreakingChanges',
	#tag : 'Model'
}

{ #category : 'instance creation' }
BrkMethod class >> class: aClassName source: aString protocol: aProtocolName [

	^ self definition: (MCMethodDefinition
			   className: aClassName asSymbol
			   classIsMeta: false
			   selector: (OCParser parseFaultyMethod: aString) selector
			   category: aProtocolName
			   timeStamp: ''
			   source: aString)
]

{ #category : 'instance creation' }
BrkMethod class >> definition: aMethodDefinition [

	^ self new setDefinition: aMethodDefinition
]

{ #category : 'accessing' }
BrkMethod >> ast [
	"A method that this Pharo cannot parse still has a tree, with an error in it."

	^ ast ifNil: [ ast := OCParser parseFaultyMethod: source ]
]

{ #category : 'accessing' }
BrkMethod >> behaviorName [

	^ isClassSide
		  ifTrue: [ className , ' class' ]
		  ifFalse: [ className asString ]
]

{ #category : 'analysis' }
BrkMethod >> body [
	"My code without my selector, my comments and my spaces. Arguments and temporary variables have numbers, so that a method keeps its body when it is renamed."

	| names |
	names := self localNames.
	^ String streamContents: [ :stream | self writeBodyOf: self ast body on: stream names: names ]
]

{ #category : 'accessing' }
BrkMethod >> className [

	^ className
]

{ #category : 'copying' }
BrkMethod >> conflictNamed: aSelector in: aClass between: traitNames [
	"What Pharo writes in a class when several of its traits have code for this name: a method that only signals an error. Pharo still takes it for me when it compares methods."

	^ self copy
		  setOrigin: self originName;
		  setClass: aClass selector: aSelector;
		  setConflictBetween: traitNames;
		  yourself
]

{ #category : 'accessing' }
BrkMethod >> conflictingTraits [
	"The names of the traits that all have code for me, or an empty array."

	^ conflictingTraits ifNil: [ #(  ) ]
]

{ #category : 'analysis' }
BrkMethod >> deprecation [
	"The message that says that nobody should call me any more, or nil."

	^ self messages
		  detect: [ :each | (each selector beginsWith: 'deprecated:') and: [ self isSelf: each receiver ] ]
		  ifNone: [ nil ]
]

{ #category : 'testing' }
BrkMethod >> hasCode [
	"Not only a message that asks a subclass to write me, not a refusal, and not a conflict."

	^ (self isAbstract or: [ self refuses or: [ self isConflict ] ]) not
]

{ #category : 'testing' }
BrkMethod >> isAbstract [

	^ (source includesSubstring: 'subclassResponsibility') and: [ self sends includes: #subclassResponsibility ]
]

{ #category : 'testing' }
BrkMethod >> isClassSide [

	^ isClassSide
]

{ #category : 'testing' }
BrkMethod >> isConflict [

	^ conflictingTraits isNotNil
]

{ #category : 'testing' }
BrkMethod >> isDeprecated [

	^ (source includesSubstring: 'deprecated:') and: [ self deprecation isNotNil ]
]

{ #category : 'testing' }
BrkMethod >> isExample [

	^ self pragmaNames includesAny: #( #example #example: #example:order: #gtExample #script #script: #sampleInstance )
]

{ #category : 'testing' }
BrkMethod >> isForTools [
	"A tool finds me by my pragma and calls me: the inspector, the menu of the world or the settings browser."

	^ self pragmaNames includesAny:
		  #( #inspectorPresentationOrder:title: #inspectorPresentationOrder:title:if: #gtInspectorPresentationOrder:
		     #worldMenu #systemsettings )
]

{ #category : 'testing' }
BrkMethod >> isHarmlessToCall [
	"I send no message, so that nil can take the place of my arguments and a new object can run me."

	^ self messages isEmpty and: [ self ast pragmas isEmpty and: [ (self ast isFaulty or: [ self isAbstract ]) not ] ]
]

{ #category : 'testing' }
BrkMethod >> isInitialization [

	^ self selector beginsWith: 'initialize'
]

{ #category : 'testing' }
BrkMethod >> isRequired [
	"I only say that somebody else must write me. Then another trait can, without a conflict."

	^ #( subclassResponsibility explicitRequirement ) anySatisfy: [ :each |
		  (source includesSubstring: each) and: [ self onlySends: each ] ]
]

{ #category : 'private' }
BrkMethod >> isSelf: aNode [
	"By its name: the tree of a method that is not compiled does not know more."

	^ aNode isVariable and: [ aNode name asString = 'self' ]
]

{ #category : 'testing' }
BrkMethod >> isTrivial [
	"Many methods have the same short body, such as `^ true`. It says nothing about where the method went."

	^ self messages isEmpty and: [ self ast body statements size < 2 ]
]

{ #category : 'private' }
BrkMethod >> localNames [
	"My arguments and temporary variables, each with a name that does not change when the author gives it another one."

	| names |
	names := Dictionary new.
	self ast nodesDo: [ :each |
			| variables |
			variables := each isSequence
				             ifTrue: [ each temporaries ]
				             ifFalse: [
						             (each isMethod or: [ each isBlock ])
							             ifTrue: [ each arguments ]
							             ifFalse: [ #(  ) ] ].
			variables do: [ :variable | names at: variable name ifAbsentPut: [ 'v' , names size asString ] ] ].
	^ names
]

{ #category : 'analysis' }
BrkMethod >> messages [
	"The nodes of all messages that I send."

	^ self ast allChildren select: [ :each | each isMessage ]
]

{ #category : 'accessing' }
BrkMethod >> name [

	^ '{1}>>#{2}' format: {
			  self behaviorName.
			  selector }
]

{ #category : 'copying' }
BrkMethod >> named: aSelector in: aClass [
	"Me as aClass has me from a trait, there perhaps with another name."

	^ self copy setClass: aClass selector: aSelector
]

{ #category : 'private' }
BrkMethod >> onlySends: aSelector [
	"`self subclassResponsibility`, with or without a return."

	| statements node |
	statements := self ast body statements.
	statements size = 1 ifFalse: [ ^ false ].
	node := statements first.
	node isReturn ifTrue: [ node := node value ].
	^ node isMessage and: [ node selector = aSelector and: [ self isSelf: node receiver ] ]
]

{ #category : 'accessing' }
BrkMethod >> originName [
	"The name of the method that somebody wrote. Two traits that give the same one do not disagree."

	^ originName ifNil: [ self name ]
]

{ #category : 'accessing' }
BrkMethod >> packageName [

	^ packageName
]

{ #category : 'accessing' }
BrkMethod >> packageName: aString [

	packageName := aString
]

{ #category : 'analysis' }
BrkMethod >> pragmaNames [

	^ self ast pragmas collect: [ :each | each selector asSymbol ]
]

{ #category : 'printing' }
BrkMethod >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self name;
		nextPut: $)
]

{ #category : 'accessing' }
BrkMethod >> protocol [

	^ protocol
]

{ #category : 'analysis' }
BrkMethod >> references [
	"The names of classes and of shared variables that I read."

	^ self ast allChildren
		  select: [ :each | each isVariable and: [ each name first isUppercase ] ]
		  thenCollect: [ :each | each name asSymbol ]
]

{ #category : 'testing' }
BrkMethod >> refuses [
	"I am only here to say that nobody can call me."

	^ (source includesSubstring: 'shouldNotImplement') and: [ self sends includes: #shouldNotImplement ]
]

{ #category : 'private' }
BrkMethod >> rootNameOf: aMessageNode [
	"The class at the start of `NotFound new object: x; signal`, or nil."

	| node |
	node := aMessageNode.
	[ node isMessage or: [ node isCascade ] ] whileTrue: [ node := node receiver ].
	^ (node isVariable and: [ node name first isUppercase ]) ifTrue: [ node name asSymbol ]
]

{ #category : 'accessing' }
BrkMethod >> selector [

	^ selector
]

{ #category : 'analysis' }
BrkMethod >> sends [

	^ self messages collect: [ :each | each selector asSymbol ] as: Set
]

{ #category : 'initialization' }
BrkMethod >> setClass: aClass selector: aSelector [

	className := aClass name.
	packageName := aClass packageName.
	selector := aSelector
]

{ #category : 'initialization' }
BrkMethod >> setConflictBetween: traitNames [
	"With the source that Pharo writes, such as `add: arg1 self traitConflict`."

	| words |
	conflictingTraits := traitNames.
	words := selector numArgs = 0
		         ifTrue: [ { selector } ]
		         ifFalse: [
				         selector keywords withIndexCollect: [ :each :index |
						         '{1} arg{2}' format: {
								         each.
								         index } ] ].
	source := '{1} self traitConflict' format: { (' ' join: words) }.
	ast := nil
]

{ #category : 'initialization' }
BrkMethod >> setDefinition: aMethodDefinition [

	className := aMethodDefinition className asSymbol.
	isClassSide := aMethodDefinition classIsMeta.
	selector := aMethodDefinition selector asSymbol.
	protocol := aMethodDefinition category asString.
	source := aMethodDefinition source asString
]

{ #category : 'initialization' }
BrkMethod >> setOrigin: aName [

	originName := aName
]

{ #category : 'analysis' }
BrkMethod >> signalledExceptions [
	"The names of the classes that I signal directly."

	| names |
	names := Set new.
	self messages do: [ :each |
			(each selector = #error: and: [ self isSelf: each receiver ]) ifTrue: [ names add: #Error ].
			(each selector beginsWith: 'signal') ifTrue: [ (self rootNameOf: each) ifNotNil: [ :name | names add: name ] ] ].
	^ names
]

{ #category : 'accessing' }
BrkMethod >> source [

	^ source
]

{ #category : 'analysis' }
BrkMethod >> transformation [
	"The rule of a `deprecated:transformWith:`, as an association of two patterns, or nil."

	| keywords rule |
	self isDeprecated ifFalse: [ ^ nil ].
	keywords := self deprecation selector keywords.
	(keywords includes: 'transformWith:') ifFalse: [ ^ nil ].
	rule := self deprecation arguments at: (keywords indexOf: 'transformWith:').
	^ (rule isMessage and: [ rule selector = #'->' and: [ rule receiver isLiteralNode and: [ rule arguments first isLiteralNode ] ] ])
		  ifTrue: [ rule receiver value -> rule arguments first value ]
]

{ #category : 'analysis' }
BrkMethod >> valuesGivenToArgument: anIndex [
	"How many values I give to the block in this argument, or nil when I do not run it myself, or not always with as many."

	| name counts |
	name := (self ast arguments at: anIndex) name.
	counts := Set new.
	self messages do: [ :each |
			(each receiver isVariable and: [ each receiver name = name ]) ifTrue: [
					(each selector = #value or: [ each selector keywords allSatisfy: [ :keyword | keyword = 'value:' ] ])
						ifTrue: [ counts add: each arguments size ]
						ifFalse: [ ((each selector beginsWith: 'cull:') or: [ each selector beginsWith: 'valueWith' ]) ifTrue: [ ^ nil ] ] ] ].
	^ counts size = 1 ifTrue: [ counts anyOne ]
]

{ #category : 'analysis' }
BrkMethod >> variableNames [
	"All the names that I read or write: slots, classes, arguments."

	| names |
	names := Set new.
	self ast nodesDo: [ :each | each isVariable ifTrue: [ names add: each name asString ] ].
	^ names
]

{ #category : 'private' }
BrkMethod >> writeBodyOf: aNode on: aStream names: names [

	aNode isSequence ifTrue: [
		^ aNode statements do: [ :each | self writeBodyOf: each on: aStream names: names ] separatedBy: [ aStream nextPut: $. ] ].
	aNode isVariable ifTrue: [ ^ aStream nextPutAll: (names at: aNode name ifAbsent: [ aNode name ]) ].
	aNode isMessage ifTrue: [ aStream nextPutAll: aNode selector ].
	aNode isReturn ifTrue: [ aStream nextPut: $^ ].
	aNode isAssignment ifTrue: [ aStream nextPutAll: ':=' ].
	aNode children ifEmpty: [ ^ aStream nextPutAll: aNode formattedCode ].
	aStream nextPut: $(.
	aNode children do: [ :each | self writeBodyOf: each on: aStream names: names ] separatedBy: [ aStream space ].
	aStream nextPut: $)
]
