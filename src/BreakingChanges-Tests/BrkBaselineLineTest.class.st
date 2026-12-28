"
I test how the line of a fault is found in a clone.
"
Class {
	#name : 'BrkBaselineLineTest',
	#superclass : 'BrkGitTestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'private' }
BrkBaselineLineTest >> linesOf: aProjectName with: texts [

	^ BrkBaselineLine
		  for: {
			  ('repository' -> 'github://o/a').
			  ('project' -> aProjectName).
			  ('read' -> 'v1.0.0').
			  ('texts' -> texts).
			  ('does' -> 'asks for it') } asDictionary
		  in: folder parent parent
]

{ #category : 'running' }
BrkBaselineLineTest >> setUp [
	"The repository is its own clone. `B` is in Tonel, and `C` in FileTree, with the line ends of old Macs."

	super setUp.
	folder := (folder / 'o' / 'a') ensureCreateDirectory.
	self git: #( 'init' '--quiet' '--initial-branch=main' ).
	(folder / 'src' / 'BaselineOfB') ensureCreateDirectory.
	(folder / 'src' / 'BaselineOfC.package' / 'BaselineOfC.class' / 'instance') ensureCreateDirectory.
	self
		write: 'baselines
baseline: spec
	spec baseline: ''D'' with: [ spec repository: ''github://o/d'' ]' withInternalLineEndings
		to: 'src/BaselineOfC.package/BaselineOfC.class/instance/baseline..st'.
	self
		commit: 'BaselineOfB >> baseline: spec [
	spec requires: ''D''.
	spec project: ''D'' with: [ spec repository: ''github://o/d:main/src'' ] ]' withUnixLineEndings
		to: 'src/BaselineOfB/BaselineOfB.class.st'
		tag: 'v1.0.0'
]

{ #category : 'running' }
BrkBaselineLineTest >> tearDown [

	folder := folder parent parent.
	super tearDown
]

{ #category : 'tests' }
BrkBaselineLineTest >> testFindsTheLine [

	| lines |
	lines := self linesOf: 'B' with: #( #( '''github://o/d:main/src''' ) #( '''D''' ) ).
	self assert: lines size equals: 1.
	self assert: lines first number equals: 3.
	self assert: lines first text equals: 'spec project: ''D'' with: [ spec repository: ''github://o/d:main/src'' ] ]'.
	self assert: lines first url equals: 'https://github.com/o/a/blob/v1.0.0/src/BaselineOfB/BaselineOfB.class.st#L3'
]

{ #category : 'tests' }
BrkBaselineLineTest >> testReadsFileTree [

	| lines |
	lines := self linesOf: 'C' with: #( #( '''github://o/d''' ) ).
	self
		assert: (lines collect: [ :each | each path ] as: Array)
		equals: #( 'src/BaselineOfC.package/BaselineOfC.class/instance/baseline..st' ).
	self assert: lines first number equals: 3.
	self assert: lines first text equals: 'spec baseline: ''D'' with: [ spec repository: ''github://o/d'' ]'
]

{ #category : 'tests' }
BrkBaselineLineTest >> testTakesTheFirstWayThatFinds [

	| lines |
	lines := self linesOf: 'B' with: #( #( '''github://o/e''' ) #( '''D''' 'repository:' ) #( '''D''' ) ).
	self assert: (lines collect: [ :each | each number ] as: Array) equals: #( 3 ).
	self assertEmpty: (self linesOf: 'B' with: #( #( '''E''' ) ))
]

{ #category : 'tests' }
BrkBaselineLineTest >> testUnknownVersionHasNoLine [

	self assertEmpty: (BrkBaselineLine
		 for: {
			 ('repository' -> 'github://o/a').
			 ('project' -> 'B').
			 ('read' -> 'v9.0.0').
			 ('texts' -> #( #( '''D''' ) )).
			 ('does' -> 'asks for it') } asDictionary
		 in: folder parent parent)
]
