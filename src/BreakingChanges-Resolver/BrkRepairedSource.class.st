"
I answer the questions of the resolver of Metacello as the repositories would answer once some repairs are made. Nothing changes in the repositories: I add the versions to publish, and I change the text of a baseline after it is read.

`source` is the `MetacelloRepositorySource` that reads. I am not one of its subclasses, because only Pharo 15 has that class, and my package must load without it.

	(BrkRepairedSource on: MetacelloRepositorySource new clones: clones)
		repairs: { (BrkLineRepair in: 'github://o/a' at: 'v1.0.0' from: 'github://o/b:main' to: 'github://o/b:v2.1.0') }
"
Class {
	#name : 'BrkRepairedSource',
	#superclass : 'Object',
	#instVars : [
		'source',
		'clones',
		'repairs'
	],
	#category : 'BreakingChanges-Resolver',
	#package : 'BreakingChanges-Resolver'
}

{ #category : 'instance creation' }
BrkRepairedSource class >> on: aRepositorySource clones: aCloneFolder [

	^ self new setSource: aRepositorySource clones: aCloneFolder
]

{ #category : 'resolver' }
BrkRepairedSource >> baselineOf: aProjectName in: aRepository at: aVersion into: aReport ifFound: aBlock [

	self problemOf: aRepository ifPresent: [ :problem | ^ aReport error: #repositoryFailure text: problem ].
	^ source
		  baselineOf: aProjectName
		  in: aRepository
		  at: (self versionToRead: aVersion of: aRepository)
		  into: aReport
		  ifFound: [ :definitions |
		  aBlock value: (repairs inject: definitions into: [ :sum :each | each amend: sum of: aRepository at: aVersion ]) ]
]

{ #category : 'accessing' }
BrkRepairedSource >> defaultBranchOf: aRepository [

	^ clones defaultBranchOf: (self nameIn: aRepository)
]

{ #category : 'accessing' }
BrkRepairedSource >> definitionsOf: aProjectName in: aRepository at: aVersion [
	"The baseline as it is published, without the repairs. Nil when there is none."

	| found |
	source
		baselineOf: aProjectName
		in: aRepository
		at: aVersion
		into: BrkNoReport new
		ifFound: [ :definitions | found := definitions definitions ].
	^ found
]

{ #category : 'accessing' }
BrkRepairedSource >> does: aBranchName of: aRepository follow: aVersion [

	^ clones does: aBranchName of: (self nameIn: aRepository) follow: aVersion printString
]

{ #category : 'accessing' }
BrkRepairedSource >> nameIn: aDescription [
	"`owner/name`, or nil when the repository is not on GitHub."

	| parts |
	(aDescription beginsWith: 'github://') ifFalse: [ ^ nil ].
	parts := '/' split: (aDescription allButFirst: 'github://' size).
	parts size < 2 ifTrue: [ ^ nil ].
	^ parts first , '/' , (parts second copyUpTo: $:)
]

{ #category : 'resolver' }
BrkRepairedSource >> pharoVersion [

	^ source pharoVersion
]

{ #category : 'resolver' }
BrkRepairedSource >> pharoVersion: aPharoVersion [

	source pharoVersion: aPharoVersion
]

{ #category : 'private' }
BrkRepairedSource >> problemOf: aDescription ifPresent: aBlock [

	^ (self nameIn: aDescription) ifNotNil: [ :name |
		  (clones problemOf: name) ifNotNil: [ :problem | aBlock value: name , ': ' , problem ] ]
]

{ #category : 'accessing' }
BrkRepairedSource >> repairs: aCollection [

	repairs := aCollection
]

{ #category : 'resolver' }
BrkRepairedSource >> repositoryFor: aRepositorySpec [

	^ source repositoryFor: aRepositorySpec
]

{ #category : 'resolver' }
BrkRepairedSource >> repositoryHoldsBaselineOf: aProjectSpec ifFail: aBlock [

	self problemOf: aProjectSpec repositoryDescriptions first ifPresent: [ :problem | ^ aBlock value: problem ].
	^ source repositoryHoldsBaselineOf: aProjectSpec ifFail: aBlock
]

{ #category : 'resolver' }
BrkRepairedSource >> repositoryUrlOf: aDescription [
	"The resolver turns an error into one of its own."

	self problemOf: aDescription ifPresent: [ :problem | ^ Error signal: problem ].
	^ source repositoryUrlOf: aDescription
]

{ #category : 'initialization' }
BrkRepairedSource >> setSource: aRepositorySource clones: aCloneFolder [

	source := aRepositorySource.
	clones := aCloneFolder.
	repairs := #(  )
]

{ #category : 'resolver' }
BrkRepairedSource >> versionStringOf: aDescription [

	self problemOf: aDescription ifPresent: [ :problem | ^ nil ].
	^ source versionStringOf: aDescription
]

{ #category : 'accessing' }
BrkRepairedSource >> versionToRead: aVersion of: aRepository [
	"The place where the baseline of this version is, with the repairs."

	^ repairs inject: aVersion into: [ :version :each | each versionToRead: version of: aRepository ]
]

{ #category : 'resolver' }
BrkRepairedSource >> versionsOf: aRepository ifFail: aBlock [

	self problemOf: aRepository ifPresent: [ :problem | ^ aBlock value: problem ].
	^ repairs
		  inject: (source versionsOf: aRepository ifFail: [ :text | ^ aBlock value: text ])
		  into: [ :versions :each | each versionsWithMine: versions of: aRepository ]
]
