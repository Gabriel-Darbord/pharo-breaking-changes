"
I am a method that a composition takes from a trait: the name of the trait, the name of the method there, and the method. The name can be another one than in the class, because of `TCount @ {#size->#count}`.

	BrkTraitMethod trait: #TCount selector: #count method: method

"
Class {
	#name : 'BrkTraitMethod',
	#superclass : 'Object',
	#instVars : [
		'traitName',
		'selector',
		'method'
	],
	#category : 'BreakingChanges-Model',
	#package : 'BreakingChanges',
	#tag : 'Model'
}

{ #category : 'instance creation' }
BrkTraitMethod class >> trait: aTraitName selector: aSelector method: aMethod [

	^ self new setTrait: aTraitName selector: aSelector method: aMethod
]

{ #category : 'testing' }
BrkTraitMethod >> isRequired [

	^ method isRequired
]

{ #category : 'accessing' }
BrkTraitMethod >> method [

	^ method
]

{ #category : 'accessing' }
BrkTraitMethod >> originName [

	^ method originName
]

{ #category : 'printing' }
BrkTraitMethod >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: traitName;
		nextPutAll: ' gives ';
		nextPutAll: method name;
		nextPut: $)
]

{ #category : 'accessing' }
BrkTraitMethod >> selector [

	^ selector
]

{ #category : 'initialization' }
BrkTraitMethod >> setTrait: aTraitName selector: aSelector method: aMethod [

	traitName := aTraitName.
	selector := aSelector.
	method := aMethod
]

{ #category : 'accessing' }
BrkTraitMethod >> traitName [

	^ traitName
]
