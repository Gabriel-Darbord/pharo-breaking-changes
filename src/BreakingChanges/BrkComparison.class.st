"
I compare the code of two versions without loading it, and list what a user could miss.

My list is too long on purpose. A method that is gone from the project can still be in Pharo, for example. The images of the two versions decide later (see `BrkProver`).

	(BrkComparison old: oldVersion new: newVersion) breaks
"
Class {
	#name : 'BrkComparison',
	#superclass : 'Object',
	#instVars : [
		'old',
		'new',
		'breaks',
		'successors',
		'methodSuccessors',
		'added'
	],
	#category : 'BreakingChanges-Comparison',
	#package : 'BreakingChanges',
	#tag : 'Comparison'
}

{ #category : 'instance creation' }
BrkComparison class >> old: anOldVersion new: aNewVersion [

	^ self new setOld: anOldVersion new: aNewVersion
]

{ #category : 'private' }
BrkComparison >> add: aBreak [

	aBreak comparison: self.
	breaks add: aBreak
]

{ #category : 'comparing' }
BrkComparison >> addRemovedClass: anOldClass successor: aNewClass [

	| removed |
	removed := BrkClassRemoved new oldClass: anOldClass newClass: aNewClass.
	aNewClass ifNotNil: [
			removed replacement: ((BrkReplacement class: aNewClass name reason: 'most of its methods are the same')
					 renameClassFrom: anOldClass name;
					 yourself) ].
	self add: removed
]

{ #category : 'comparing' }
BrkComparison >> addRemovedMethod: aMethod of: anOldClass with: aNewClass [

	self add: (BrkMethodRemoved new
			 oldClass: anOldClass newClass: aNewClass;
			 method: aMethod newMethod: nil;
			 replacement: (methodSuccessors replacementOf: aMethod in: aNewClass);
			 yourself)
]

{ #category : 'accessing' }
BrkComparison >> added [
	"The names of the classes and methods that only the new version has. A method of a new class is not named again."

	^ added ifNil: [
			  added := OrderedCollection new.
			  new classes do: [ :each |
				  ((self isCompared: each) and: [ (old definedClassNamed: each name) isNil ]) ifTrue: [ added add: each name asString ] ].
			  new classesWithMethods do: [ :each |
					  ((self isCompared: each) and: [ each isExternal or: [ (old definedClassNamed: each name) isNotNil ] ]) ifTrue: [
						  each methods do: [ :method | (self isAddition: method) ifTrue: [ added add: method name ] ] ] ].
			  added sort: [ :a :b | a <= b ].
			  added ]
]

{ #category : 'accessing' }
BrkComparison >> breaks [
	"What a user of the old version could miss in the new one."

	breaks ifNil: [
			breaks := OrderedCollection new.
			self comparedClasses do: [ :each | self compareClass: each ].
			self comparedExtendedClasses do: [ :each | self compareMethodsOf: each with: (new classNamed: each name) ] ].
	^ breaks
]

{ #category : 'accessing' }
BrkComparison >> changedMethodsDo: aBlock [
	"Give the old and the new method, for each one with other code. The tests count too: their author had to change them as a user has to."

	old methods do: [ :each |
			(new classNamed: each className) ifNotNil: [ :class |
					(class localMethod: each selector classSide: each isClassSide) ifNotNil: [ :method |
						method source = each source ifFalse: [ aBlock value: each value: method ] ] ] ]
]

{ #category : 'private' }
BrkComparison >> class: aClass has: aTraitName [

	^ aClass allTraits anySatisfy: [ :each | each name = aTraitName ]
]

{ #category : 'comparing' }
BrkComparison >> compareAncestorsOf: anOldClass with: aNewClass [
	"When the whole ancestor is gone, that is said once, and here only the methods that went with it count."

	| gone lost named |
	gone := self namesOfAncestorsOf: anOldClass missingIn: aNewClass.
	gone ifEmpty: [ ^ self ].
	lost := self methodsOf: anOldClass lostBy: aNewClass from: gone.
	named := gone
		         detect: [ :each | lost anySatisfy: [ :method | method className = each ] ]
		         ifNone: [ gone detect: [ :each | self isStillThere: each ] ifNone: [ ^ self ] ].
	self add: (BrkAncestorLost new
			 oldClass: anOldClass newClass: aNewClass;
			 ancestorName: named lostMethods: lost)
]

{ #category : 'comparing' }
BrkComparison >> compareBlocksOf: aMethod with: aNewMethod of: anOldClass with: aNewClass [

	1 to: aMethod selector numArgs do: [ :index |
			| before now |
			before := aMethod valuesGivenToArgument: index.
			now := aNewMethod valuesGivenToArgument: index.
			(before isNil or: [ now isNil or: [ before = now ] ]) ifFalse: [
					self add: (BrkBlockArgumentsChanged new
							 oldClass: anOldClass newClass: aNewClass;
							 method: aMethod newMethod: aNewMethod;
							 argument: index from: before to: now) ] ]
]

{ #category : 'comparing' }
BrkComparison >> compareClass: anOldClass [

	| newClass |
	newClass := successors successorOf: anOldClass.
	(newClass isNil or: [ newClass name ~= anOldClass name ]) ifTrue: [ ^ self addRemovedClass: anOldClass successor: newClass ].
	newClass isTrait = anOldClass isTrait ifFalse: [ ^ self add: (BrkTypeChanged new oldClass: anOldClass newClass: newClass) ].
	self compareVariablesOf: anOldClass with: newClass.
	self compareAncestorsOf: anOldClass with: newClass.
	self compareMethodsOf: anOldClass with: newClass.
	self compareTraitMethodsOf: anOldClass with: newClass.
	self compareConflictsOf: anOldClass with: newClass.
	self compareDutiesOf: anOldClass with: newClass
]

{ #category : 'comparing' }
BrkComparison >> compareCodeOf: aMethod with: aNewMethod of: anOldClass with: aNewClass [
	"The method did something, and the new one only signals an error."

	| break |
	(aMethod hasCode and: [ aNewMethod hasCode not ]) ifFalse: [ ^ self ].
	break := (aNewMethod isConflict
		          ifTrue: [ BrkTraitConflict ]
		          ifFalse: [ BrkMethodAbstract ]) new.
	self add: (break
			 oldClass: anOldClass newClass: aNewClass;
			 method: aMethod newMethod: aNewMethod)
]

{ #category : 'comparing' }
BrkComparison >> compareConflictsOf: anOldClass with: aNewClass [
	"A method that the old class wrote itself is compared with the others."

	#( false true ) do: [ :side |
			(aNewClass conflictsOnClassSide: side) do: [ :each |
					((anOldClass localMethod: each selector classSide: side) isNotNil or: [ self isConflict: each saidOfATraitOf: anOldClass ])
						ifFalse: [
								(self methodBefore: each in: anOldClass) ifNotNil: [ :before |
										self add: (BrkTraitConflict new
												 oldClass: anOldClass newClass: aNewClass;
												 method: before newMethod: each) ] ] ] ]
]

{ #category : 'comparing' }
BrkComparison >> compareDutiesOf: anOldClass with: aNewClass [
	"A class with abstract methods is made to have subclasses. A new abstract method is work for each of them."

	(anOldClass methods anySatisfy: [ :each | each isAbstract ]) ifFalse: [ ^ self ].
	aNewClass methods do: [ :each |
			(each isAbstract and: [ (anOldClass lookup: each selector classSide: each isClassSide) isNil ]) ifTrue: [
					self add: (BrkMethodAbstract new
							 oldClass: anOldClass newClass: aNewClass;
							 method: each newMethod: each) ] ]
]

{ #category : 'comparing' }
BrkComparison >> compareExceptionsOf: aMethod with: aNewMethod of: anOldClass with: aNewClass [

	| before now |
	before := aMethod signalledExceptions.
	now := aNewMethod signalledExceptions.
	now ifEmpty: [ ^ self ].
	before do: [ :each |
			(now anySatisfy: [ :name | name = each or: [ self exception: name isKindOf: each ] ]) ifFalse: [
					self add: (BrkExceptionChanged new
							 oldClass: anOldClass newClass: aNewClass;
							 method: aMethod newMethod: aNewMethod;
							 exception: each newExceptions: now) ] ]
]

{ #category : 'comparing' }
BrkComparison >> compareMethod: aMethod with: aNewMethod of: anOldClass with: aNewClass [

	self
		compareExceptionsOf: aMethod
		with: aNewMethod
		of: anOldClass
		with: aNewClass.
	self
		compareBlocksOf: aMethod
		with: aNewMethod
		of: anOldClass
		with: aNewClass.
	self
		compareCodeOf: aMethod
		with: aNewMethod
		of: anOldClass
		with: aNewClass
]

{ #category : 'comparing' }
BrkComparison >> compareMethodsOf: anOldClass with: aNewClass [
	"aNewClass is nil when the new version has no method for a class of another project."

	anOldClass methods do: [ :each |
			(old isTestPackage: each packageName) ifFalse: [
					| now |
					now := aNewClass ifNotNil: [ aNewClass lookup: each selector classSide: each isClassSide ].
					now ifNil: [ self addRemovedMethod: each of: anOldClass with: aNewClass ] ifNotNil: [
							now source = each source ifFalse: [
									self
										compareMethod: each
										with: now
										of: anOldClass
										with: aNewClass ] ] ] ]
]

{ #category : 'comparing' }
BrkComparison >> compareTraitMethod: aMethod of: anOldClass with: aNewClass [

	| now |
	now := aNewClass lookup: aMethod selector classSide: aMethod isClassSide.
	now ifNil: [ ^ self addRemovedMethod: aMethod of: anOldClass with: aNewClass ].
	self
		compareCodeOf: aMethod
		with: now
		of: anOldClass
		with: aNewClass
]

{ #category : 'comparing' }
BrkComparison >> compareTraitMethodsOf: anOldClass with: aNewClass [
	"The class can still use the trait, and leave out a method of it or no longer give it a second name. What the trait itself lost, or lost with the whole trait, is said elsewhere."

	#( false true ) do: [ :side |
			(anOldClass traitSelectorsOnClassSide: side) asArray sorted
				select: [ :each |
						(anOldClass localMethod: each classSide: side) isNil and: [
								self
									isTraitMethod: each
									onClassSide: side
									leftOutOf: aNewClass
									from: anOldClass ] ]
				thenDo: [ :each |
						self
							compareTraitMethod: ((anOldClass traitMethod: each classSide: side) named: each in: anOldClass)
							of: anOldClass
							with: aNewClass ] ]
]

{ #category : 'comparing' }
BrkComparison >> compareVariablesOf: anOldClass with: aNewClass [

	| kinds |
	kinds := {
		         (#slot -> [ :class | class slots -> class allSlots ]).
		         (#classSlot -> [ :class | class classSlots -> class allClassSlots ]).
		         (#classVariable -> [ :class | class classVariables -> class allClassVariables ]).
		         (#pool -> [ :class | class pools -> class allPools ]) }.
	kinds do: [ :kind |
			| now |
			now := (kind value value: aNewClass) value.
			(kind value value: anOldClass) key do: [ :each |
					(now includes: each) ifFalse: [
							self add: (BrkVariableRemoved new
									 oldClass: anOldClass newClass: aNewClass;
									 variable: each kind: kind key) ] ] ]
]

{ #category : 'private' }
BrkComparison >> comparedClasses [

	^ (old classes select: [ :each | self isCompared: each ]) sorted: [ :a :b | a name <= b name ]
]

{ #category : 'private' }
BrkComparison >> comparedExtendedClasses [

	^ (old extendedClasses select: [ :each | self isCompared: each ]) sorted: [ :a :b | a name <= b name ]
]

{ #category : 'accessing' }
BrkComparison >> deprecations [
	"The methods that nobody should call from the new version on. They still work."

	^ new methods select: [ :each |
			  each isDeprecated and: [
					  (new isTestPackage: each packageName) not and: [
						  (self oldMethodOf: each) ifNil: [ false ] ifNotNil: [ :method | method isDeprecated not ] ] ] ]
]

{ #category : 'private' }
BrkComparison >> exception: aClassName isKindOf: anAncestorName [
	"Who handles the ancestor also handles the class. When the ancestor is gone, that is said about the ancestor."

	anAncestorName = #Exception ifTrue: [ ^ true ].
	((old definedClassNamed: anAncestorName) isNotNil and: [ (new definedClassNamed: anAncestorName) isNil ]) ifTrue: [ ^ true ].
	(new definedClassNamed: aClassName) ifNotNil: [ :class | ^ class inheritsFrom: anAncestorName ].
	^ (self class environment classNamed: aClassName)
		  ifNil: [ false ]
		  ifNotNil: [ :class | class allSuperclasses anySatisfy: [ :each | each name = anAncestorName ] ]
]

{ #category : 'private' }
BrkComparison >> isAddition: aMethod [
	"A method that every object has already, such as `printOn:` or `initialize`, is nothing new to call."

	^ (new isTestPackage: aMethod packageName) not and: [
			  (aMethod protocol includesSubstring: 'private') not and: [
					  (self isKnownByAll: aMethod) not and: [
							  (self isNewMethod: aMethod) and: [
									  (old classNamed: aMethod className)
										  ifNil: [ true ]
										  ifNotNil: [ :class | (class lookup: aMethod selector classSide: aMethod isClassSide) isNil ] ] ] ] ]
]

{ #category : 'testing' }
BrkComparison >> isCompared: aClass [
	"Tests and baselines are not code that a user calls, and a manifest only holds settings of the critiques. A baseline is compared by its groups, once it is loaded."

	(aClass name beginsWith: 'BaselineOf') ifTrue: [ ^ false ].
	(aClass name beginsWith: 'ConfigurationOf') ifTrue: [ ^ false ].
	(aClass inheritsFrom: #PackageManifest) ifTrue: [ ^ false ].
	aClass isTestClass ifTrue: [ ^ false ].
	^ aClass isExternal or: [ (aClass version isTestPackage: aClass packageName) not ]
]

{ #category : 'private' }
BrkComparison >> isConflict: aNewMethod saidOfATraitOf: anOldClass [
	"The conflict is in a trait that the class used already, and the trait had the method before."

	aNewMethod className = anOldClass name ifTrue: [ ^ false ].
	(self class: anOldClass has: aNewMethod className) ifFalse: [ ^ false ].
	^ (old definedClassNamed: aNewMethod className)
		  ifNil: [ false ]
		  ifNotNil: [ :trait | (self methodBefore: aNewMethod in: trait) isNotNil ]
]

{ #category : 'private' }
BrkComparison >> isKnown: aMethod aboveClass: aClass [
	"The last superclass can be one of Pharo, with more methods than Object. One that only asks a subclass for the method does not count."

	| class |
	class := aClass isTrait ifFalse: [ self class environment classNamed: aClass allSuperclassNames last ].
	class ifNil: [ class := Object ].
	aMethod isClassSide ifTrue: [ class := class class ].
	^ (class lookupSelector: aMethod selector)
		  ifNil: [ false ]
		  ifNotNil: [ :method | (#( subclassResponsibility shouldNotImplement ) includes: method markerOrNil) not ]
]

{ #category : 'private' }
BrkComparison >> isKnownByAll: aMethod [

	^ aMethod isClassSide
		  ifTrue: [ Object class canUnderstand: aMethod selector ]
		  ifFalse: [ Object canUnderstand: aMethod selector ]
]

{ #category : 'testing' }
BrkComparison >> isNewMethod: aMethod [
	"The class had no such method of its own."

	^ (self oldMethodOf: aMethod) isNil
]

{ #category : 'private' }
BrkComparison >> isStillThere: aClassName [
	"A class that the old version does not define comes from Pharo or from another project."

	^ (old definedClassNamed: aClassName) isNil or: [ (new definedClassNamed: aClassName) isNotNil ]
]

{ #category : 'private' }
BrkComparison >> isTraitMethod: aSelector onClassSide: aBoolean leftOutOf: aNewClass from: anOldClass [
	"The trait still has the method, and the class does not get it from there."

	| use original trait |
	use := (anOldClass compositionOnClassSide: aBoolean) uses detect: [ :each |
		       (anOldClass methodOf: each named: aSelector classSide: aBoolean) isNotNil ].
	original := use originalOf: aSelector.
	trait := new definedClassNamed: use traitName.
	^ trait isNotNil and: [
			  (trait lookup: original classSide: aBoolean) isNotNil and: [
					  (original ~= aSelector or: [ self usesTrait: use traitName in: aNewClass ]) and: [
						  (aNewClass traitMethod: aSelector classSide: aBoolean) isNil ] ] ]
]

{ #category : 'private' }
BrkComparison >> methodBefore: aConflict in: anOldClass [
	"The method with code that the old class had, or nil. The files of the project do not have the methods of a superclass from Pharo or from another project."

	^ (anOldClass lookup: aConflict selector classSide: aConflict isClassSide)
		  ifNil: [ (self isKnown: aConflict aboveClass: anOldClass) ifTrue: [ aConflict named: aConflict selector in: anOldClass ] ]
		  ifNotNil: [ :method | method hasCode ifTrue: [ method named: aConflict selector in: anOldClass ] ]
]

{ #category : 'private' }
BrkComparison >> methodsOf: anOldClass lostBy: aNewClass from: classNames [
	"What the class left out of a trait was never there."

	^ (classNames flatCollect: [ :each | (old definedClassNamed: each) ifNil: [ #(  ) ] ifNotNil: [ :class | class methods ] ])
		  select: [ :each |
				  (anOldClass lookup: each selector classSide: each isClassSide) isNotNil and: [
					  (aNewClass lookup: each selector classSide: each isClassSide) isNil ] ]
]

{ #category : 'private' }
BrkComparison >> namesOfAncestorsOf: anOldClass missingIn: aNewClass [
	"An ancestor with a new name is not missing."

	| now |
	now := aNewClass allSuperclassNames asSet.
	aNewClass withSuperclasses do: [ :each | now addAll: (each allTraits collect: [ :trait | trait name ]) ].
	^ anOldClass allSuperclassNames , (anOldClass allTraits collect: [ :each | each name ]) reject: [ :each |
			  each isNil or: [
					  (now includes: each) or: [
							  (old definedClassNamed: each)
								  ifNil: [ false ]
								  ifNotNil: [ :class |
								  (successors successorOf: class) ifNil: [ false ] ifNotNil: [ :successor | now includes: successor name ] ] ] ] ]
]

{ #category : 'accessing' }
BrkComparison >> new [

	^ new
]

{ #category : 'accessing' }
BrkComparison >> newMethodsNamed: aSelector [

	^ new methods select: [ :each | each selector = aSelector and: [ self isNewMethod: each ] ]
]

{ #category : 'accessing' }
BrkComparison >> old [

	^ old
]

{ #category : 'private' }
BrkComparison >> oldMethodOf: aNewMethod [

	^ (old classNamed: aNewMethod className) ifNotNil: [ :class |
		  class localMethod: aNewMethod selector classSide: aNewMethod isClassSide ]
]

{ #category : 'initialization' }
BrkComparison >> setOld: anOldVersion new: aNewVersion [

	old := anOldVersion.
	new := aNewVersion.
	successors := BrkClassSuccessors old: old new: new.
	methodSuccessors := BrkMethodSuccessors comparison: self
]

{ #category : 'accessing' }
BrkComparison >> userOfTrait: aTraitName [
	"A class that has the trait in both versions, or nil."

	^ old classes
		  detect: [ :each |
				  each isTrait not and: [
						  (self class: each has: aTraitName) and: [
							  (new definedClassNamed: each name) ifNil: [ false ] ifNotNil: [ :class | self class: class has: aTraitName ] ] ] ]
		  ifNone: [ nil ]
]

{ #category : 'private' }
BrkComparison >> usesTrait: aTraitName in: aClass [

	^ aClass withSuperclasses anySatisfy: [ :each | self class: each has: aTraitName ]
]
