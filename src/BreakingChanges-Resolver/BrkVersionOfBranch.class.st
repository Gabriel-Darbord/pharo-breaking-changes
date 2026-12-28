"
I publish what a branch already has: the fault of the last version is not there any more.

	BrkVersionOfBranch in: 'github://o/a' at: 'v1.0.0' from: 'main'
"
Class {
	#name : 'BrkVersionOfBranch',
	#superclass : 'BrkRepair',
	#instVars : [
		'branch'
	],
	#category : 'BreakingChanges-Resolver',
	#package : 'BreakingChanges-Resolver'
}

{ #category : 'instance creation' }
BrkVersionOfBranch class >> in: aRepository at: aVersion from: aBranchName [

	^ self new
		  setRepository: aRepository version: aVersion;
		  setBranch: aBranchName;
		  yourself
]

{ #category : 'testing' }
BrkVersionOfBranch >> changesSameAs: aRepair [
	"Another repair of the same version is chosen when I did not help."

	^ repository = aRepair repository and: [ version = aRepair version ]
]

{ #category : 'testing' }
BrkVersionOfBranch >> publishesBranchOf: aRepository at: aVersionName [

	^ repository = aRepository and: [ version = aVersionName ]
]

{ #category : 'initialization' }
BrkVersionOfBranch >> setBranch: aBranchName [

	branch := aBranchName
]

{ #category : 'accessing' }
BrkVersionOfBranch >> text [

	^ 'Publish a new version from the branch `{1}`, which already has the repair.' format: { branch }
]

{ #category : 'trying' }
BrkVersionOfBranch >> versionToRead: aVersion of: aRepository [

	^ (aRepository = repository and: [ aVersion printString = version ])
		  ifTrue: [ self branch: branch ]
		  ifFalse: [ aVersion ]
]
