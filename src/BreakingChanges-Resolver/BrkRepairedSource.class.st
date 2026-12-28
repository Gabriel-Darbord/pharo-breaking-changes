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
		'repairs',
		'opened',
		'baselinesRead'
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
	baselinesRead add: {
		aRepository.
		aVersion printString }.
	^ source
		  baselineOf: aProjectName
		  in: aRepository
		  at: (self versionToRead: aVersion of: aRepository)
		  into: aReport
		  ifFound: [ :definitions |
		  aBlock value: (repairs inject: definitions into: [ :sum :each | each amend: sum of: aRepository at: aVersion ]) ]
]

{ #category : 'accessing' }
BrkRepairedSource >> baselinesRead [
	"What the resolver read since it got these repairs: pairs of a repository and the name of a version. A repair of another baseline changed nothing."

	^ baselinesRead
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
BrkRepairedSource >> description: aDescription withVersion: aName [
	"`github://o/b:main/src` and `github://o/b/src` become `github://o/b:v1.0.0/src`."

	| parts |
	parts := '/' split: (aDescription allButFirst: 'github://' size).
	^ String streamContents: [ :stream |
		  stream
			  nextPutAll: 'github://';
			  nextPutAll: parts first;
			  nextPut: $/;
			  nextPutAll: (parts second copyUpTo: $:);
			  nextPut: $:;
			  nextPutAll: aName.
		  (parts allButFirst: 2) do: [ :each |
			  stream
				  nextPut: $/;
				  nextPutAll: each ] ]
]

{ #category : 'accessing' }
BrkRepairedSource >> does: aBranchName of: aRepository follow: aVersion [

	^ clones does: aBranchName of: (self nameIn: aRepository) follow: aVersion printString
]

{ #category : 'accessing' }
BrkRepairedSource >> hasVersions: aName [
	"Whether the clone has some, also when the resolver does not see them."

	^ clones hasVersions: aName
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

{ #category : 'private' }
BrkRepairedSource >> open: aDescription of: aName [
	"Give Iceberg its copy of the clone, at the version of the first address, as if it made the clone for this address. Iceberg opens a repository at the branch `master` when the address names no version, and fails when there is no such branch. An address that names no version is a fault that the resolver must tell, so I open the repository at its default branch before. The address keeps its folder, because Iceberg takes the one of the first address."

	| place version |
	(opened includes: aName) ifTrue: [ ^ self ].
	opened add: aName.
	place := ('/' split: aDescription) at: 4.
	(place includes: $:) ifTrue: [ version := place copyAfter: $: ].
	clones copy: aName at: version.
	version ifNotNil: [ ^ self ].
	[ source repositoryAt: (self description: aDescription withVersion: (clones defaultBranchOf: aName)) ]
		on: Error
		do: [ :error | "The resolver meets it too, and tells it." ]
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

	| name |
	name := (self nameIn: aDescription) ifNil: [ ^ self ].
	(clones problemOf: name) ifNotNil: [ :problem | ^ aBlock value: ('{1}: {2}' format: { name. problem }) ].
	self open: aDescription of: name
]

{ #category : 'accessing' }
BrkRepairedSource >> repairs: aCollection [
	"A new resolution begins."

	repairs := aCollection.
	baselinesRead := Set new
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
	opened := Set new.
	self repairs: #(  )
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
