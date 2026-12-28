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
BrkGitProject >> hasChangedCode [
	"Whether the packages differ from the commit. Other files say nothing: a build often writes some beside the packages."

	| run |
	run := self git: {
			       'status'.
			       '--porcelain'.
			       '--untracked-files=all'.
			       '--'.
			       (BrkVersionReader sourceFolderIn: folder) fullName }.
	run succeeded ifFalse: [ BrkError signal: 'Git does not say what changed: ' , run message ].
	^ run log trimBoth isNotEmpty
]

{ #category : 'testing' }
BrkGitProject >> isRepository [

	^ folder exists and: [ (self git: #( 'rev-parse' '--git-dir' )) succeeded ]
]

{ #category : 'versions' }
BrkGitProject >> lastTag [
	"The version that came before the files as they are, or nil. When the commit has a tag, and the code did not change since, the files are that version, and the tag before it counts."

	^ self hasChangedCode
		  ifTrue: [ self tagAt: 'HEAD' ]
		  ifFalse: [ self tagBefore: 'HEAD' ]
]

{ #category : 'private' }
BrkGitProject >> linesOf: aString with: texts in: aPath from: anInteger [
	"For Git, a file with the line ends of old Macs has one line."

	| lines |
	lines := aString splitOn: Character cr.
	^ ((1 to: lines size) select: [ :index | texts allSatisfy: [ :each | (lines at: index) includesSubstring: each ] ]) collect: [
		  :index |
		  {
			  aPath.
			  (anInteger + index - 1).
			  (lines at: index) } ]
]

{ #category : 'reading' }
BrkGitProject >> linesWith: texts at: aName in: patterns [
	"The lines of a version that have all the texts, as arrays with the path, the number and the line. A pattern is one of Git, for the paths."

	| arguments run |
	arguments := OrderedCollection withAll: #( '-c' 'core.quotepath=off' 'grep' '-I' '-n' '-F' ).
	texts
		do: [ :each |
			arguments
				add: '-e';
				add: each ]
		separatedBy: [ arguments add: '--and' ].
	arguments
		add: aName;
		add: '--';
		addAll: patterns.
	run := self git: arguments asArray.
	run succeeded ifFalse: [ ^ #(  ) ].
	^ ((run log splitOn: Character lf) reject: [ :each | each isEmpty ]) flatCollect: [ :each |
		  | rest path number |
		  rest := (each allButFirst: aName size + 1) readStream.
		  path := rest upTo: $:.
		  number := (rest upTo: $:) asInteger.
		  self
			  linesOf: rest upToEnd
			  with: texts
			  in: path
			  from: number ]
]

{ #category : 'reading' }
BrkGitProject >> pathsAt: aName [
	"The files of a version, without writing them."

	| run |
	run := self git: {
		       '-c'.
		       'core.quotepath=off'.
		       'ls-tree'.
		       '-r'.
		       '--name-only'.
		       aName }.
	^ run succeeded
		  ifTrue: [ run log lines ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'initialization' }
BrkGitProject >> setFolder: aFileReference [

	folder := aFileReference
]

{ #category : 'versions' }
BrkGitProject >> tagAt: aName [
	"The tag of a commit, or else the nearest one among its ancestors, or nil."

	| commit run |
	commit := self commitNamed: aName.
	commit ifNil: [ ^ nil ].
	run := self git: {
			       'describe'.
			       '--tags'.
			       '--abbrev=0'.
			       commit }.
	^ run succeeded ifTrue: [ run log trimBoth ]
]

{ #category : 'versions' }
BrkGitProject >> tagBefore: aName [
	"The nearest tag among the ancestors of a commit, or nil."

	^ self tagAt: aName , '^'
]

{ #category : 'versions' }
BrkGitProject >> tags [

	| run |
	run := self git: #( 'tag' '--list' ).
	^ run succeeded
		  ifTrue: [ run log lines reject: [ :each | each isEmpty ] ]
		  ifFalse: [ #(  ) ]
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
