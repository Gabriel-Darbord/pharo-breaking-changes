"
I test that a project that fails, or that does not end, stops none of the others. A paper image answers for the resolver.
"
Class {
	#name : 'BrkReadyCheckTest',
	#superclass : 'TestCase',
	#instVars : [
		'folder',
		'check'
	],
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'private' }
BrkReadyCheckTest >> projectsNamed: names [

	^ names collect: [ :each |
		  (BrkReadyProject named: each)
			  version: 'v1.0.0';
			  yourself ]
]

{ #category : 'private' }
BrkReadyCheckTest >> readyAnswer [

	^ {
		  ('resolves' -> true).
		  ('resolvesOnceRepaired' -> true).
		  ('faults' -> Array new).
		  ('pharo' -> Array new) } asDictionary
]

{ #category : 'running' }
BrkReadyCheckTest >> setUp [

	super setUp.
	folder := FileLocator temp asFileReference / ('breaking-changes-test-' , UUID new asString36).
	check := BrkReadyCheck stockImage: nil in: folder / 'work' clones: folder / 'clones'
]

{ #category : 'running' }
BrkReadyCheckTest >> tearDown [

	folder ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
BrkReadyCheckTest >> testOneProjectStopsNoOther [
	"The first does not end, the image of the second one dies, the resolver fails for the third one, and the check itself for the fourth one."

	| projects image |
	projects := self projectsNamed: #( 'o/a' 'o/b' 'o/c' 'o/d' 'o/e' ).
	image := BrkPaperImage new
		         at: 'o/a' do: [ :job | BrkRun status: 137 log: '' ];
		         at: 'o/b' do: [ :job | BrkRun status: 1 log: 'no memory' ];
		         at: 'o/c' do: [ :job | self write: { ('crash' -> 'False does not understand') } asDictionary for: job ];
		         at: 'o/d' do: [ :job | Error signal: 'the disk is full' ];
		         at: 'o/e' do: [ :job | self write: self readyAnswer for: job ];
		         yourself.
	check seconds: 7.
	check images: {
		image.
		image }.
	check resolve: projects.
	self assert: (projects collect: [ :each | each state ]) equals: #( unknown unknown unknown unknown ready ).
	self assert: projects first problem equals: 'The resolver did not end in 7 seconds'.
	self assert: (projects second problem includesSubstring: 'no memory').
	self assert: (projects third problem includesSubstring: 'False does not understand').
	self assert: (projects fourth problem includesSubstring: 'the disk is full')
]

{ #category : 'tests' }
BrkReadyCheckTest >> testProjectWithoutVersionIsNotResolved [

	| project |
	project := BrkReadyProject named: 'o/a'.
	check images: { BrkPaperImage new }.
	check resolve: { project }.
	self assert: project state equals: #unversioned
]

{ #category : 'tests' }
BrkReadyCheckTest >> testTheJobSaysWhatToResolve [

	| job image |
	image := BrkPaperImage new
		         at: 'o/a' do: [ :aJob |
			         job := aJob.
			         self write: self readyAnswer for: aJob ];
		         yourself.
	check images: { image }.
	check resolve: (self projectsNamed: #( 'o/a' )).
	self assert: (job at: 'repository') equals: 'github://o/a'.
	self assert: (job at: 'version') equals: 'v1.0.0'.
	self assert: (job at: 'clones') equals: (folder / 'clones') fullName
]

{ #category : 'tests' }
BrkReadyCheckTest >> testTwoVersionsOfOneProject [
	"They are resolved at the same time, and each one gets its own answer."

	| projects image |
	projects := self projectsNamed: #( 'o/a' 'o/a' ).
	projects second version: 'v2.0.0'.
	image := BrkPaperImage new
		         at: 'o/a' do: [ :job |
			         (Delay forMilliseconds: 50) wait.
			         self
				         write: (self readyAnswer
					          at: 'resolves' put: (job at: 'version') = 'v2.0.0';
					          yourself)
				         for: job ];
		         yourself.
	check images: {
		image.
		image }.
	check resolve: projects.
	self assert: (projects collect: [ :each | each state ]) equals: #( repairable ready )
]

{ #category : 'private' }
BrkReadyCheckTest >> write: aDictionary for: aJob [

	(aJob at: 'output') asFileReference writeStreamDo: [ :stream | STONJSON put: aDictionary onStream: stream ].
	^ BrkRun status: 0 log: ''
]
