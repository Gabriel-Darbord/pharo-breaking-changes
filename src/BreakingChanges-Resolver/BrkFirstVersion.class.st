"
I publish the first version of a repository that has none, from one of its branches.

	BrkFirstVersion in: 'github://o/a' from: 'main'
"
Class {
	#name : 'BrkFirstVersion',
	#superclass : 'BrkRepair',
	#instVars : [
		'branch'
	],
	#category : 'BreakingChanges-Resolver',
	#package : 'BreakingChanges-Resolver'
}

{ #category : 'instance creation' }
BrkFirstVersion class >> in: aRepository from: aBranchName [

	^ self new
		  setRepository: aRepository version: nil;
		  setBranch: aBranchName;
		  yourself
]

{ #category : 'testing' }
BrkFirstVersion >> changesAnyOf: aCollection [

	^ aCollection includes: {
		  repository.
		  self newVersion }
]

{ #category : 'accessing' }
BrkFirstVersion >> newVersion [

	^ 'v1.0.0'
]

{ #category : 'initialization' }
BrkFirstVersion >> setBranch: aBranchName [

	branch := aBranchName
]

{ #category : 'accessing' }
BrkFirstVersion >> text [

	^ 'Publish a first version, such as `{1}`, from the branch `{2}`. A baseline can name only a version.' format: {
		  self newVersion.
		  branch }
]

{ #category : 'trying' }
BrkFirstVersion >> versionToRead: aVersion of: aRepository [

	^ (aRepository = repository and: [ aVersion printString = self newVersion ])
		  ifTrue: [ self branch: branch ]
		  ifFalse: [ aVersion ]
]

{ #category : 'trying' }
BrkFirstVersion >> versionsWithMine: versions of: aRepository [

	^ aRepository = repository
		  ifTrue: [ self planned: self newVersion in: versions ]
		  ifFalse: [ versions ]
]
