"
I give a second name to some methods of a composition. They keep their first name too.

	BrkTraitComposition from: 'TCount @ {#size->#count}'

"
Class {
	#name : 'BrkTraitAliases',
	#superclass : 'BrkTraitComposition',
	#instVars : [
		'inner',
		'aliases'
	],
	#category : 'BreakingChanges-Model',
	#package : 'BreakingChanges',
	#tag : 'Model'
}

{ #category : 'instance creation' }
BrkTraitAliases class >> on: aComposition aliases: aDictionary [

	^ self new setInner: aComposition aliases: aDictionary
]

{ #category : 'accessing' }
BrkTraitAliases >> aliasNames [

	^ inner aliasNames , aliases keys
]

{ #category : 'accessing' }
BrkTraitAliases >> members [

	^ { self }
]

{ #category : 'methods' }
BrkTraitAliases >> methodNamed: aSelector from: aBlock [

	^ inner methodNamed: (aliases at: aSelector ifAbsent: [ aSelector ]) from: aBlock
]

{ #category : 'accessing' }
BrkTraitAliases >> onClassSide [

	^ inner onClassSide
]

{ #category : 'methods' }
BrkTraitAliases >> ownMethodsNamed: aSelector from: aBlock [

	^ inner ownMethodsNamed: aSelector from: aBlock
]

{ #category : 'initialization' }
BrkTraitAliases >> setInner: aComposition aliases: aDictionary [

	inner := aComposition.
	aliases := aDictionary
]

{ #category : 'accessing' }
BrkTraitAliases >> traitNames [

	^ inner traitNames
]
