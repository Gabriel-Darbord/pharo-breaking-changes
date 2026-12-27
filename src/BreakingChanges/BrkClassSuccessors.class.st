"
I find the class that took the place of a class that is gone.

A class with another name keeps most of its methods. I compare the selectors and the bodies of the two classes, and take the new class that shares the most, when it shares at least half.

	(BrkClassSuccessors old: oldVersion new: newVersion) successorOf: aClass
"
Class {
	#name : 'BrkClassSuccessors',
	#superclass : 'Object',
	#instVars : [
		'old',
		'new',
		'found'
	],
	#category : 'BreakingChanges-Comparison',
	#package : 'BreakingChanges',
	#tag : 'Comparison'
}

{ #category : 'instance creation' }
BrkClassSuccessors class >> old: anOldVersion new: aNewVersion [

	^ self new setOld: anOldVersion new: aNewVersion
]

{ #category : 'private' }
BrkClassSuccessors >> bestCandidateFor: anOldClass [

	| candidates |
	anOldClass methods ifEmpty: [ ^ nil ].
	candidates := new classes select: [ :each |
			              each isTrait = anOldClass isTrait and: [
				              each isTestClass = anOldClass isTestClass and: [ (old definedClassNamed: each name) isNil ] ] ].
	candidates ifEmpty: [ ^ nil ].
	candidates := candidates collect: [ :each | (self likenessOf: anOldClass and: each) -> each ].
	^ (candidates detectMax: [ :each | each key ]) in: [ :best | best key >= 0.5 ifTrue: [ best value ] ]
]

{ #category : 'private' }
BrkClassSuccessors >> likenessOf: anOldClass and: aNewClass [
	"From 0 to 1. A method with the same selector and the same body counts twice as much as one with only the same selector."

	| points |
	points := 0.
	anOldClass methods do: [ :each |
			(aNewClass localMethod: each selector classSide: each isClassSide) ifNotNil: [ :method |
					points := points + 1.
					(self
						 sameBody: each
						 as: method
						 renamed: anOldClass name
						 to: aNewClass name) ifTrue: [ points := points + 1 ] ] ].
	^ points / (2 * (anOldClass methods size max: aNewClass methods size))
]

{ #category : 'private' }
BrkClassSuccessors >> sameBody: aMethod as: anotherMethod renamed: anOldName to: aNewName [

	^ (aMethod body copyReplaceAll: anOldName with: aNewName) = anotherMethod body
]

{ #category : 'initialization' }
BrkClassSuccessors >> setOld: anOldVersion new: aNewVersion [

	old := anOldVersion.
	new := aNewVersion.
	found := Dictionary new
]

{ #category : 'accessing' }
BrkClassSuccessors >> successorOf: anOldClass [
	"The class of the new version that users of the old one take now, or nil. It is the class itself when its name did not change."

	^ found
		  at: anOldClass name
		  ifAbsentPut: [ (new definedClassNamed: anOldClass name) ifNil: [ self bestCandidateFor: anOldClass ] ]
]
