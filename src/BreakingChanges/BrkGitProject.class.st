"
I am a Git repository that holds the versions of a project. I write the files of a version in a folder. I change nothing in the repository, not even its index.

	(BrkGitProject in: 'my-project' asFileReference)
		export: 'v1.0.0' to: 'old' asFileReference
"
Class {
	#name : 'BrkGitProject',
	#superclass : 'Object',
	#instVars : [
		'folder'
	],
	#category : 'BreakingChanges-Model',
	#package : 'BreakingChanges',
	#tag : 'Model'
}

{ #category : 'instance creation' }
BrkGitProject class >> in: aFileReference [

	^ self new setFolder: aFileReference asFileReference
]

{ #category : 'versions' }
BrkGitProject >> commitNamed: aName [
	"The identifier of the commit that a tag, a branch or a short identifier names, or nil."

	| run |
	run := self git: {
			       'rev-parse'.
			       '--verify'.
			       '--quiet'.
			       '--end-of-options'.
			       (aName , '^{commit}') }.
	^ run succeeded ifTrue: [ run log trimBoth ]
]

{ #category : 'versions' }
BrkGitProject >> export: aName to: aFileReference [
	"All the files of the version. `git archive` would leave out those that the author marked so, such as the tests."

	| commit index prefix |
	commit := (self commitNamed: aName) ifNil: [
			          BrkError signal: ('The repository {1} has no version {2}' format: {
						           folder fullName.
						           aName }) ].
	aFileReference ensureCreateDirectory.
	index := aFileReference parent / (aFileReference basename , '-index').
	prefix := '--prefix=' , aFileReference fullName , '/'.
	{
		{
			'read-tree'.
			commit }.
		{
			'checkout-index'.
			'--all'.
			'--force'.
			prefix } } do: [ :each |
			| run |
			run := (BrkCommand arguments: #( 'git' ) , each in: self topFolder)
				       variable: 'GIT_INDEX_FILE' value: index fullName;
				       seconds: 600;
				       run.
			run succeeded ifFalse: [ BrkError signal: 'Git does not write the version: ' , run message ] ].
	index ensureDelete.
	^ aFileReference
]

{ #category : 'accessing' }
BrkGitProject >> folder [

	^ folder
]

{ #category : 'private' }
BrkGitProject >> git: someArguments [

	^ (BrkCommand arguments: #( 'git' ) , someArguments in: folder)
		  seconds: 600;
		  run
]

{ #category : 'testing' }
BrkGitProject >> isRepository [

	^ folder exists and: [ (self git: #( 'rev-parse' '--git-dir' )) succeeded ]
]

{ #category : 'initialization' }
BrkGitProject >> setFolder: aFileReference [

	folder := aFileReference
]

{ #category : 'versions' }
BrkGitProject >> tagBefore: aName [
	"The nearest tag among the ancestors of a commit, or nil."

	| commit run |
	commit := self commitNamed: aName.
	commit ifNil: [ ^ nil ].
	run := self git: {
			       'describe'.
			       '--tags'.
			       '--abbrev=0'.
			       (commit , '^') }.
	^ run succeeded ifTrue: [ run log trimBoth ]
]

{ #category : 'accessing' }
BrkGitProject >> topFolder [
	"My folder can be a folder inside the repository. A bare repository has no top."

	| run |
	run := self git: #( 'rev-parse' '--show-toplevel' ).
	^ (run succeeded and: [ run log trimBoth isNotEmpty ])
		  ifTrue: [ run log trimBoth asFileReference ]
		  ifFalse: [ folder ]
]
