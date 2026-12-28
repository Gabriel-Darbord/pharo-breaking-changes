"
I stand for a `BrkCloneFolder` whose repositories are all up to date. The branch of each one is `main`.
"
Class {
	#name : 'BrkPaperClones',
	#superclass : 'Object',
	#instVars : [
		'problems',
		'followers',
		'versioned',
		'copies'
	],
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'accessing' }
BrkPaperClones >> copies [
	"Pairs of a repository and what was asked first of it."

	^ copies
]

{ #category : 'accessing' }
BrkPaperClones >> copy: aName at: aRefName [

	copies add: aName -> aRefName
]

{ #category : 'accessing' }
BrkPaperClones >> defaultBranchOf: aName [

	^ 'main'
]

{ #category : 'accessing' }
BrkPaperClones >> does: aBranchName of: aName follow: aVersionName [

	^ followers includes: aName
]

{ #category : 'accessing' }
BrkPaperClones >> follow: aName [
	"The branch of this repository has all that its versions have."

	followers add: aName
]

{ #category : 'accessing' }
BrkPaperClones >> hasVersions: aName [

	^ versioned includes: aName
]

{ #category : 'accessing' }
BrkPaperClones >> hideVersionsOf: aName [
	"It has some, and the resolver does not see them."

	versioned add: aName
]

{ #category : 'initialization' }
BrkPaperClones >> initialize [

	super initialize.
	problems := Dictionary new.
	followers := Set new.
	versioned := Set new.
	copies := OrderedCollection new
]

{ #category : 'accessing' }
BrkPaperClones >> problem: aString of: aName [

	problems at: aName put: aString
]

{ #category : 'accessing' }
BrkPaperClones >> problemOf: aName [

	^ problems at: aName ifAbsent: [ nil ]
]
