"
I am one trait, with all its methods.

	(BrkTraitComposition from: 'TCount') traitNames ""#( TCount )""

"
Class {
	#name : 'BrkTraitUse',
	#superclass : 'BrkTraitComposition',
	#instVars : [
		'traitName'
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
BrkTraitUse >> members [

	^ { self }
]

{ #category : 'methods' }
BrkTraitUse >> methodNamed: aSelector from: aBlock [

	^ (aBlock value: traitName value: aSelector) ifNotNil: [ :method |
		  BrkTraitMethod trait: traitName selector: aSelector method: method ]
]

{ #category : 'methods' }
BrkTraitUse >> ownMethodsNamed: aSelector from: aBlock [

	^ (self methodNamed: aSelector from: aBlock) ifNil: [ #(  ) ] ifNotNil: [ :method | { method } ]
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
BrkTraitUse >> setName: aSymbol [

	traitName := aSymbol
]

{ #category : 'accessing' }
BrkTraitUse >> traitName [

	^ traitName
]

{ #category : 'accessing' }
BrkTraitUse >> traitNames [

	^ { traitName }
]
