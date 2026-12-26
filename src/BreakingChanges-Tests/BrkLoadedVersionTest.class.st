"
I check the order in which a version tries to load.

	BrkLoadedVersionTest run: #testLoadTriesAgainWithoutClones

"
Class {
	#name : 'BrkLoadedVersionTest',
	#superclass : 'TestCase',
	#instVars : [
		'folder',
		'workspace',
		'loads'
	],
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'private' }
BrkLoadedVersionTest >> load: aBlock [
	"The block gets the names, and whether another load left a clone. It answers the problem or nil."

	^ (BrkPaperVersion of: BrkVersionBuilder new version)
		  workspace: workspace;
		  refuse: [ :names :clones |
				  | dependency isUsed |
				  loads add: names.
				  dependency := clones / 'dependency'.
				  isUsed := dependency exists.
				  dependency ensureCreateFile.
				  aBlock value: names value: isUsed ];
		  load;
		  yourself
]

{ #category : 'running' }
BrkLoadedVersionTest >> setUp [

	super setUp.
	folder := (FileReference newTempFilePrefix: 'loads' suffix: '') ensureCreateDirectory.
	workspace := (BrkWorkspace folder: folder / 'work' stockImage: nil)
		             clones: (folder / 'shared') ensureCreateDirectory;
		             groups: #( 'Tests' );
		             yourself.
	(workspace clones / 'dependency') ensureCreateFile.
	loads := OrderedCollection new
]

{ #category : 'running' }
BrkLoadedVersionTest >> tearDown [

	folder ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
BrkLoadedVersionTest >> testDefaultGroupIsTheLastTry [
	"Each new try has no clones. The first problem without them is the one to tell."

	| loaded |
	loaded := self load: [ :names :isUsed |
			          (isUsed or: [ names = #( 'default' ) ])
				          ifTrue: [ isUsed ifTrue: [ 'The clone is there' ] ]
				          ifFalse: [ 'No group Tests' ] ].
	self assert: loaded isLoaded.
	self assert: loads asArray equals: #( #( 'Tests' ) #( 'Tests' ) #( 'default' ) ).
	self assert: (loaded warning endsWith: 'Pharo says: No group Tests')
]

{ #category : 'tests' }
BrkLoadedVersionTest >> testLoadOnce [

	self assert: (self load: [ :names :isUsed | nil ]) isLoaded.
	self assert: loads asArray equals: #( #( 'Tests' ) )
]

{ #category : 'tests' }
BrkLoadedVersionTest >> testLoadTriesAgainWithoutClones [
	"Pharo 15 can fail to use a clone that is already there. That is no fault of the version."

	| loaded |
	loaded := self load: [ :names :isUsed |
		          isUsed ifTrue: [ 'Instance of IceMetacelloProjectRegistration did not understand #register' ] ].
	self assert: loaded isLoaded.
	self assert: loaded warning isNil.
	self assert: loads asArray equals: #( #( 'Tests' ) #( 'Tests' ) )
]

{ #category : 'tests' }
BrkLoadedVersionTest >> testNoLoad [

	| loaded |
	loaded := self load: [ :names :isUsed | 'Name not found' ].
	self deny: loaded isLoaded.
	self assert: loaded problem equals: 'Name not found'
]
