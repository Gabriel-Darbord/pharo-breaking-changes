"
I leave out some methods of a composition.

	BrkTraitComposition from: 'TCount - {#reset}'

"
Class {
	#name : 'BrkTraitExclusion',
	#superclass : 'BrkTraitComposition',
	#instVars : [
		'inner',
		'excluded'
	],
	#category : 'BreakingChanges-Model',
	#package : 'BreakingChanges',
	#tag : 'Model'
}

{ #category : 'instance creation' }
BrkTraitExclusion class >> on: aComposition excluded: selectors [

	^ self new setInner: aComposition excluded: selectors
]

{ #category : 'accessing' }
BrkTraitExclusion >> aliasNames [

	^ inner aliasNames copyWithoutAll: excluded
]

{ #category : 'accessing' }
BrkTraitExclusion >> members [

	^ { self }
]

{ #category : 'methods' }
BrkTraitExclusion >> methodNamed: aSelector from: aBlock [

	^ (excluded includes: aSelector) ifFalse: [ inner methodNamed: aSelector from: aBlock ]
]

{ #category : 'accessing' }
BrkTraitExclusion >> onClassSide [

	^ inner onClassSide
]

{ #category : 'methods' }
BrkTraitExclusion >> ownMethodsNamed: aSelector from: aBlock [

	^ (excluded includes: aSelector)
		  ifTrue: [ #(  ) ]
		  ifFalse: [ inner ownMethodsNamed: aSelector from: aBlock ]
]

{ #category : 'initialization' }
BrkTraitExclusion >> setInner: aComposition excluded: selectors [

	inner := aComposition.
	excluded := selectors
]

{ #category : 'accessing' }
BrkTraitExclusion >> traitNames [

	^ inner traitNames
]
