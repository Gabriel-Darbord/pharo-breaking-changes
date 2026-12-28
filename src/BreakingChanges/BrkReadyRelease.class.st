"
I am all that one version of a repository has to change, for all the projects of a catalog. One new version of this repository can bring all of it.

`changes` has the lines of the baselines for the text of each repair, and `projects` are those that need me.
"
Class {
	#name : 'BrkReadyRelease',
	#superclass : 'Object',
	#instVars : [
		'repository',
		'version',
		'changes',
		'projects'
	],
	#category : 'BreakingChanges-Ready',
	#package : 'BreakingChanges',
	#tag : 'Ready'
}

{ #category : 'instance creation' }
BrkReadyRelease class >> of: aRepositoryName at: aVersionName [

	^ self new setRepository: aRepositoryName version: aVersionName
]

{ #category : 'adding' }
BrkReadyRelease >> add: aRepair for: aFault of: aProject [

	projects add: aProject.
	(changes at: aRepair text ifAbsentPut: [ BrkReadyChange for: aRepair ]) addFault: aFault
]

{ #category : 'accessing' }
BrkReadyRelease >> changes [

	^ changes values asArray sorted: [ :one :other | one text <= other text ]
]

{ #category : 'comparing' }
BrkReadyRelease >> isBefore: aRelease [
	"The one that more projects need. Then the one that is enough for more of them."

	| mine others |
	mine := {
		        self projects size.
		        self projectsWithNoOther size }.
	others := {
		          aRelease projects size.
		          aRelease projectsWithNoOther size }.
	mine = others ifTrue: [ ^ self label asLowercase <= aRelease label asLowercase ].
	^ mine first = others first
		  ifTrue: [ mine second > others second ]
		  ifFalse: [ mine first > others first ]
]

{ #category : 'accessing' }
BrkReadyRelease >> label [

	^ version ifNil: [ repository , ', which has no version' ] ifNotNil: [ repository , ' ' , version ]
]

{ #category : 'accessing' }
BrkReadyRelease >> projects [
	"Those that need me."

	^ projects asArray sorted: [ :one :other | one label asLowercase <= other label asLowercase ]
]

{ #category : 'accessing' }
BrkReadyRelease >> projectsWithNoOther [
	"Those that resolve once I am published, and nothing else."

	^ self projects select: [ :each |
		  each state = #repairable and: [ (each repairs collect: [ :repair | repair place ] as: Set) size = 1 ] ]
]

{ #category : 'accessing' }
BrkReadyRelease >> repository [

	^ repository
]

{ #category : 'initialization' }
BrkReadyRelease >> setRepository: aRepositoryName version: aVersionName [

	repository := aRepositoryName.
	version := aVersionName.
	changes := Dictionary new.
	projects := Set new
]

{ #category : 'accessing' }
BrkReadyRelease >> version [
	"Nil when the repository has none."

	^ version
]
