"
I am one trait in the composition of a class, with the methods that the class leaves out and those that get a second name.

	(((BrkTraitUse of: #TCount) without: #( reset )) withAliases: { #size -> #count }) originalOf: #size ""#count""
"
Class {
	#name : 'BrkTraitUse',
	#superclass : 'Object',
	#instVars : [
		'traitName',
		'excluded',
		'aliases',
		'isPreferred'
	],
	#category : 'BreakingChanges-Model',
	#package : 'BreakingChanges',
	#tag : 'Model'
}

{ #category : 'instance creation' }
BrkTraitUse class >> of: aTraitName [

	^ self new setName: aTraitName asSymbol
]

{ #category : 'accessing' }
BrkTraitUse >> aliasNames [

	^ aliases keys
]

{ #category : 'copying' }
BrkTraitUse >> asPreferred [
	"The trait of `withPrecedenceOf:`. Its methods win over those of the other traits."

	^ self copy setPreferred
]

{ #category : 'testing' }
BrkTraitUse >> hasAlias: aSelector [
	"Pharo sees no conflict in a second name: the first trait that has it wins."

	^ aliases includesKey: aSelector
]

{ #category : 'initialization' }
BrkTraitUse >> initialize [

	super initialize.
	excluded := #(  ).
	aliases := Dictionary new.
	isPreferred := false
]

{ #category : 'testing' }
BrkTraitUse >> isPreferred [

	^ isPreferred
]

{ #category : 'accessing' }
BrkTraitUse >> originalOf: aSelector [
	"The name that the method has in the trait, or nil when the class leaves it out."

	^ aliases at: aSelector ifAbsent: [ (excluded includes: aSelector) ifFalse: [ aSelector ] ]
]

{ #category : 'printing' }
BrkTraitUse >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: traitName;
		nextPut: $)
]

{ #category : 'initialization' }
BrkTraitUse >> setExcluded: selectors aliases: aDictionary [

	excluded := selectors.
	aliases := aDictionary
]

{ #category : 'initialization' }
BrkTraitUse >> setName: aSymbol [

	traitName := aSymbol
]

{ #category : 'initialization' }
BrkTraitUse >> setPreferred [

	isPreferred := true
]

{ #category : 'accessing' }
BrkTraitUse >> traitName [

	^ traitName
]

{ #category : 'copying' }
BrkTraitUse >> withAliases: associations [
	"Each one goes from the new name to the name in the trait."

	^ self copy setExcluded: excluded aliases: (aliases copy
			   addAll: associations asDictionary;
			   yourself)
]

{ #category : 'copying' }
BrkTraitUse >> without: selectors [

	^ self copy setExcluded: excluded , selectors aliases: aliases
]
