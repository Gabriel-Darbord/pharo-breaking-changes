"
I test how a clone is brought up to date. Its server is a repository in the same temporary folder.
"
Class {
	#name : 'BrkCloneFolderTest',
	#superclass : 'BrkGitTestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'private' }
BrkCloneFolderTest >> clones [

	^ BrkCloneFolder in: folder / 'clones' marks: folder / 'marks'
]

{ #category : 'running' }
BrkCloneFolderTest >> setUp [
	"The clone does not have the last version."

	super setUp.
	self commit: 'one' to: 'code.txt' tag: 'v1.0.0'.
	self git: {
		'clone'.
		'--quiet'.
		folder fullName.
		(folder / 'clones' / 'o' / 'a') fullName }.
	self commit: 'two' to: 'code.txt' tag: 'v2.0.0'
]

{ #category : 'private' }
BrkCloneFolderTest >> tags [

	^ (BrkGitProject in: folder / 'clones' / 'o' / 'a') tags
]

{ #category : 'tests' }
BrkCloneFolderTest >> testBranch [

	| clones |
	clones := self clones.
	clones problemOf: 'o/a'.
	self assert: (clones defaultBranchOf: 'o/a') equals: 'main'.
	self assert: (clones does: 'main' of: 'o/a' follow: 'v2.0.0').
	self deny: (clones does: 'main' of: 'o/a' follow: 'v3.0.0')
]

{ #category : 'tests' }
BrkCloneFolderTest >> testBranchThatDoesNotFollow [
	"The version was made on another branch."

	self git: #( 'checkout' '--quiet' '-b' 'other' ).
	self commit: 'three' to: 'code.txt' tag: 'v3.0.0'.
	self clones problemOf: 'o/a'.
	self deny: (self clones does: 'main' of: 'o/a' follow: 'v3.0.0')
]

{ #category : 'tests' }
BrkCloneFolderTest >> testBringsNewVersions [

	self assert: self tags equals: #( 'v1.0.0' ).
	self assert: (self clones problemOf: 'o/a') isNil.
	self assert: self tags equals: #( 'v1.0.0' 'v2.0.0' )
]

{ #category : 'tests' }
BrkCloneFolderTest >> testCopyCanReceiveNewCommits [
	"Iceberg fetches when it opens a copy, and somebody can have published a commit since the clone was brought up to date. I fetch with its library, because the command `git` makes the folders that it misses."

	| clones copy repository |
	clones := self clones
		          copies: folder / 'copies';
		          yourself.
	clones problemOf: 'o/a'.
	clones copy: 'o/a' at: 'v1.0.0'.
	self commit: 'three' to: 'code.txt' tag: 'v3.0.0'.
	copy := folder / 'copies' / 'o' / 'a'.
	repository := LGitRepository on: copy.
	repository open.
	(LGitRemote of: repository named: 'origin')
		lookup;
		fetch.
	self
		assert: ((BrkGitProject in: copy) commitNamed: 'refs/remotes/origin/main')
		equals: ((BrkGitProject in: folder) commitNamed: 'v3.0.0').
	self assert: self tags equals: #( 'v1.0.0' 'v2.0.0' )
]

{ #category : 'tests' }
BrkCloneFolderTest >> testCopyIsAtTheVersion [
	"The clone stays as it is."

	| clones project |
	clones := self clones
		          copies: folder / 'copies';
		          yourself.
	clones problemOf: 'o/a'.
	project := BrkGitProject in: folder / 'copies' / 'o' / 'a'.
	clones copy: 'o/a' at: 'v1.0.0'.
	self assert: (project commitNamed: 'HEAD') equals: (project commitNamed: 'v1.0.0').
	self assert: project tags equals: #( 'v1.0.0' 'v2.0.0' )
]

{ #category : 'tests' }
BrkCloneFolderTest >> testCopyOfABranchIsUpToDate [
	"The clone was made before the second version."

	| clones project |
	clones := self clones
		          copies: folder / 'copies';
		          yourself.
	clones problemOf: 'o/a'.
	project := BrkGitProject in: folder / 'copies' / 'o' / 'a'.
	clones copy: 'o/a' at: nil.
	self assert: (project commitNamed: 'HEAD') equals: (project commitNamed: 'v2.0.0').
	self assert: (project commitNamed: 'refs/heads/main') equals: (project commitNamed: 'v2.0.0')
]

{ #category : 'tests' }
BrkCloneFolderTest >> testFollowsTheDefaultBranch [
	"The project keeps its old branch, and shows another one first."

	self clones problemOf: 'o/a'.
	self assert: (self clones defaultBranchOf: 'o/a') equals: 'main'.
	self git: #( 'checkout' '--quiet' '-b' 'next' ).
	(folder / 'marks') ensureDeleteAll.
	self assert: (self clones problemOf: 'o/a') isNil.
	self assert: (self clones defaultBranchOf: 'o/a') equals: 'next'
]

{ #category : 'tests' }
BrkCloneFolderTest >> testReadsAnEmptyRepositoryAgain [
	"Its clone has no default branch. This was a problem for all runs but the first one."

	self git: #( 'init' '--quiet' '--bare' 'empty' ).
	self git: #( 'clone' '--quiet' 'empty' 'clones/o/b' ).
	self assert: (self clones problemOf: 'o/b') isNil.
	self assertEmpty: (BrkGitProject in: folder / 'clones' / 'o' / 'b') tags
]

{ #category : 'tests' }
BrkCloneFolderTest >> testRefusesAFolderThatIsNoClone [
	"The server is itself a repository, just above the clones. Its tag would be lost."

	| tags |
	tags := (BrkGitProject in: folder) tags.
	#( 'o/../..' '../..' './o' 'o/' ) do: [ :each |
		self assert: (self clones problemOf: each) equals: 'there is no such public repository' ].
	self assert: (BrkGitProject in: folder) tags equals: tags.
	self deny: (folder / 'marks') exists
]

{ #category : 'tests' }
BrkCloneFolderTest >> testSaysWhetherThereAreVersions [

	self clones problemOf: 'o/a'.
	self assert: (self clones hasVersions: 'o/a').
	self git: #( '-C' 'clones/o/a' 'tag' '--delete' 'v1.0.0' 'v2.0.0' ).
	self git: #( '-C' 'clones/o/a' 'tag' 'v3' ).
	self deny: (self clones hasVersions: 'o/a')
]

{ #category : 'tests' }
BrkCloneFolderTest >> testTellsTheProblemThatAnotherImageMet [

	| mark |
	mark := (folder / 'marks' / 'o__b') ensureCreateDirectory.
	mark / 'ending' writeStreamDo: [ :stream | stream nextPutAll: 'there is no such public repository' ].
	self assert: (self clones problemOf: 'o/b') equals: 'there is no such public repository'
]

{ #category : 'tests' }
BrkCloneFolderTest >> testTellsWhatGitSays [

	self git: #( '-C' 'clones/o/a' 'remote' 'set-url' 'origin' 'no-such-folder' ).
	self
		assert: (self clones problemOf: 'o/a')
		equals: 'Git cannot read it: ''no-such-folder'' does not appear to be a git repository'
]

{ #category : 'tests' }
BrkCloneFolderTest >> testWorksOnceInARun [
	"The second folder is the one of another image."

	self clones problemOf: 'o/a'.
	self commit: 'three' to: 'code.txt' tag: 'v3.0.0'.
	self assert: (self clones problemOf: 'o/a') isNil.
	self assert: self tags equals: #( 'v1.0.0' 'v2.0.0' ).
	(folder / 'marks') ensureDeleteAll.
	self clones problemOf: 'o/a'.
	self assert: self tags equals: #( 'v1.0.0' 'v2.0.0' 'v3.0.0' )
]
