"
I test the faults and the repairs with the resolver of Pharo, on repositories that exist only in my tests. I need Pharo 15, and I am skipped in the others.

The root is always `A`, in `github://o/a`.
"
Class {
	#name : 'BrkRepairedResolutionTest',
	#superclass : 'TestCase',
	#instVars : [
		'source',
		'clones',
		'platform'
	],
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'private' }
BrkRepairedResolutionTest >> add: aName branchWith: aString [

	| address |
	address := 'github://o/' , aName asLowercase , ':main'.
	source readFrom: address baseline: ((self class environment at: #MetacelloBaselineDefinitions)
		 baselineClassNamed: 'BaselineOf' , aName
		 method: (self methodWith: aString)
		 repository: address)
]

{ #category : 'private' }
BrkRepairedResolutionTest >> add: aName version: aVersion baseline: aString [
	"`B` is in the repository `github://o/b`."

	source
		repository: 'github://o/' , aName asLowercase
		version: aVersion
		project: aName
		baseline: (self methodWith: aString)
]

{ #category : 'private' }
BrkRepairedResolutionTest >> methodWith: aString [

	^ 'baseline: spec

	<baseline>
	spec for: #common do: [
		{1} ]' format: { aString }
]

{ #category : 'private' }
BrkRepairedResolutionTest >> run [

	^ (BrkRepairedResolution root: 'github://o/a:v1.0.0' project: 'A' source: (BrkRepairedSource on: source clones: clones))
		  run;
		  yourself
]

{ #category : 'running' }
BrkRepairedResolutionTest >> setUp [
	"The usual platform would clone the repositories."

	| environment |
	super setUp.
	BrkRepairedResolution isPossible ifFalse: [ ^ self skip: 'This Pharo has no new version selection' ].
	environment := self class environment.
	source := (environment at: #MetacelloMVSRecordedRepositorySource) new.
	clones := BrkPaperClones new.
	platform := MetacelloPlatform current.
	MetacelloPlatform current: MetacelloPlatform new
]

{ #category : 'running' }
BrkRepairedResolutionTest >> tearDown [

	platform ifNotNil: [ MetacelloPlatform current: platform ].
	super tearDown
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testAddressPutTogetherFromPieces [

	| resolution |
	self
		add: 'A'
		version: 'v1.0.0'
		baseline:
		'| version | version := ''main''. spec baseline: ''B'' with: [ spec repository: (''github://o/b:{1}'' format: { version }) ]'.
	self add: 'B' version: 'v1.0.0' baseline: 'spec package: ''B'''.
	resolution := self run.
	self
		assert: (self textsOf: resolution)
		equals: #( 'github://o/a v1.0.0: Write `github://o/b:v1.0.0` instead of `github://o/b:main`.' ).
	self assert: resolution resolvesOnceRepaired
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testAdviceThatNobodyNeedsIsLeftOut [
	"The old version of C asks for a group that B never had."

	| resolution |
	self
		add: 'A'
		version: 'v1.0.0'
		baseline:
		'spec baseline: ''C'' with: [ spec repository: ''github://o/c:v1.0.0'' ]; baseline: ''D'' with: [ spec repository: ''github://o/d:v1.0.0'' ]'.
	self add: 'D' version: 'v1.0.0' baseline: 'spec baseline: ''C'' with: [ spec repository: ''github://o/c:v2.0.0'' ]'.
	self
		add: 'C'
		version: 'v1.0.0'
		baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v1.0.0''; loads: #( ''Tools'' ) ]'.
	self add: 'C' version: 'v2.0.0' baseline: 'spec package: ''C'''.
	self add: 'B' version: 'v1.0.0' baseline: 'spec package: ''B'''.
	resolution := self run.
	self assert: resolution resolvesOnceRepaired.
	self assert: (resolution faults collect: [ :each | each kind ] as: Array) equals: #( #majorConflict )
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testBaselineThatDoesNotRun [
	"The place says what to look for in the file."

	| resolution places |
	self add: 'A' version: 'v1.0.0' baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v1.0.0'' ]'.
	self add: 'B' version: 'v1.0.0' baseline: 'spec package: ''B''. self prepare: spec at: 1'.
	resolution := self run.
	self assert: resolution faults size equals: 1.
	self assert: resolution faults first kind equals: #baselineFailure.
	places := resolution faults first places.
	self assert: (places collect: [ :each | each at: 'repository' ] as: Array) equals: #( 'github://o/b' ).
	self assert: (places first at: 'texts') equals: #( #( 'prepare:' ) ).
	self deny: resolution resolvesOnceRepaired
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testBranchBecomesTheNewestVersion [

	| resolution fault |
	self add: 'A' version: 'v1.0.0' baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:main/src'' ]'.
	self add: 'B' version: 'v1.9.0' baseline: 'spec package: ''B'''.
	self add: 'B' version: 'v1.10.0' baseline: 'spec package: ''B'''.
	resolution := self run.
	self deny: resolution resolves.
	self assert: resolution resolvesOnceRepaired.
	self assertEmpty: resolution left.
	self assert: resolution faults size equals: 1.
	fault := resolution faults first.
	self assert: fault kind equals: #unversionedReference.
	self assert: (fault places first at: 'texts') first equals: #( '''github://o/b:main/src''' ).
	self
		assert: (self textsOf: resolution)
		equals: #( 'github://o/a v1.0.0: Write `github://o/b:v1.10.0/src` instead of `github://o/b:main/src`.' )
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testBranchThatDoesNotHelpGivesWayToTheLine [
	"The baseline has the address in no text, so nobody can see that the branch asks for the same."

	| resolution text |
	text := 'spec baseline: ''B'' with: [ spec repository: (String withAll: ''github://o'' , ''/b:main'') ]'.
	self add: 'A' version: 'v1.0.0' baseline: text.
	self add: 'A' branchWith: text.
	self add: 'B' version: 'v1.0.0' baseline: 'spec package: ''B'''.
	clones follow: 'o/a'.
	resolution := self run.
	self
		assert: (self textsOf: resolution)
		equals: #( 'github://o/a v1.0.0: Write `github://o/b:v1.0.0` instead of `github://o/b:main`.' ).
	self assert: resolution resolvesOnceRepaired
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testConflictAsksForTheHighestFirstNumber [

	| resolution |
	self
		add: 'A'
		version: 'v1.0.0'
		baseline:
		'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v1.0.0'' ]; baseline: ''C'' with: [ spec repository: ''github://o/c:v1.0.0'' ]'.
	self add: 'C' version: 'v1.0.0' baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v2.0.0'' ]'.
	#( 'v1.0.0' 'v2.0.0' 'v2.1.0' ) do: [ :each | self add: 'B' version: each baseline: 'spec package: ''B''' ].
	resolution := self run.
	self assert: resolution faults first kind equals: #majorConflict.
	self
		assert: (self textsOf: resolution)
		equals: #( 'github://o/a v1.0.0: Write `github://o/b:v2.1.0` instead of `github://o/b:v1.0.0`.' ).
	self assert: resolution resolvesOnceRepaired
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testConflictOfFirstNumbersThatNoVersionHas [

	| resolution |
	self
		add: 'A'
		version: 'v1.0.0'
		baseline:
		'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v4.0.0'' ]; baseline: ''C'' with: [ spec repository: ''github://o/c:v1.0.0'' ]'.
	self add: 'C' version: 'v1.0.0' baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v5.0.0'' ]'.
	self add: 'B' version: 'v1.0.0' baseline: 'spec package: ''B'''.
	resolution := self run.
	self
		assert: (self textsOf: resolution)
		equals: #( 'github://o/a v1.0.0: Write `github://o/b:v1.0.0` instead of `github://o/b:v4.0.0`.'
			   'github://o/c v1.0.0: Write `github://o/b:v1.0.0` instead of `github://o/b:v5.0.0`.' ).
	self assert: resolution resolvesOnceRepaired
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testConflictWithAnUnusualSpelling [
	"The usual spelling comes first only among the versions with the same first number."

	| resolution |
	self
		add: 'A'
		version: 'v1.0.0'
		baseline:
		'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v1.0.0'' ]; baseline: ''C'' with: [ spec repository: ''github://o/c:v1.0.0'' ]'.
	self add: 'C' version: 'v1.0.0' baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:2.0.0'' ]'.
	self add: 'B' version: 'v1.0.0' baseline: 'spec package: ''B'''.
	self add: 'B' version: '2.0.0' baseline: 'spec package: ''B'''.
	resolution := self run.
	self
		assert: (self textsOf: resolution)
		equals: #( 'github://o/a v1.0.0: Write `github://o/b:2.0.0` instead of `github://o/b:v1.0.0`.' ).
	self assert: resolution resolvesOnceRepaired
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testFaultBehindAnotherOneIsFound [
	"The resolver does not go on behind a fault."

	| resolution |
	self add: 'A' version: 'v1.0.0' baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b'' ]'.
	self add: 'B' version: 'v2.0.0' baseline: 'spec baseline: ''C'' with: [ spec repository: ''github://o/c:dev'' ]'.
	self add: 'C' version: 'v3.0.0' baseline: 'spec package: ''C'''.
	resolution := self run.
	self assert: (self textsOf: resolution) equals: #( 'github://o/a v1.0.0: Write `github://o/b:v2.0.0` instead of `github://o/b`.'
		   'github://o/b v2.0.0: Write `github://o/c:v3.0.0` instead of `github://o/c:dev`.' ).
	self assert: resolution resolvesOnceRepaired
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testFaultOfAPlannedVersionIsForTheFirstOne [
	"`v1.0.0` of B does not exist, so nobody can look for it."

	| resolution places |
	self add: 'A' version: 'v1.0.0' baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b'' ]'.
	source repository: 'github://o/b' versions: #(  ).
	self add: 'B' branchWith: 'spec baseline: ''C'' with: [ spec repository: ''github://o/c'' ]'.
	self add: 'C' version: 'v1.0.0' baseline: 'spec package: ''C'''.
	resolution := self run.
	self assert: resolution resolvesOnceRepaired.
	places := resolution faultsAsJSON flatCollect: [ :fault |
		          (fault at: 'repairs') collect: [ :each | (each at: 'repository') -> (each at: 'version') ] ].
	self assertCollection: places hasSameElements: {
		('github://o/a' -> 'v1.0.0').
		('github://o/b' -> nil).
		('github://o/b' -> nil) }
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testGroupComesBackToTheNewestBaseline [
	"The next version has the group, and all that the newest one asks for."

	| resolution |
	self
		add: 'A'
		version: 'v1.0.0'
		baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v1.0.0''; loads: #( ''default'' ''Tools'' ) ]'.
	self add: 'B' version: 'v1.0.0' baseline: 'spec package: ''B''; package: ''Old''; group: ''Tools'' with: #( ''B'' ''Old'' )'.
	self add: 'B' version: 'v1.1.0' baseline: 'spec package: ''B''; baseline: ''C'' with: [ spec repository: ''github://o/c:main'' ]'.
	self add: 'C' version: 'v1.0.0' baseline: 'spec package: ''C'''.
	resolution := self run.
	self
		assertCollection: (self textsOf: resolution)
		hasSameElements: #( 'github://o/b v1.1.0: Publish `v1.1.1` with the group `Tools`, as `v1.0.0` has it.'
			   'github://o/b v1.1.0: Write `github://o/c:v1.0.0` instead of `github://o/c:main`.' ).
	self assert: resolution resolvesOnceRepaired.
	self assert: resolution needs equals: #( 'github://o/b' 'github://o/c' )
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testGroupMissingBecauseOfAConflictIsNoFault [
	"A selects the old version of B for all. C asks for the new one, which has the group."

	| resolution |
	self
		add: 'A'
		version: 'v1.0.0'
		baseline:
		'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v1.0.0'' ]; baseline: ''C'' with: [ spec repository: ''github://o/c:v1.0.0'' ]'.
	self
		add: 'C'
		version: 'v1.0.0'
		baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v2.0.0''; loads: #( ''Tools'' ) ]'.
	self add: 'B' version: 'v1.0.0' baseline: 'spec package: ''B'''.
	self add: 'B' version: 'v2.0.0' baseline: 'spec package: ''B''; group: ''Tools'' with: #( ''B'' )'.
	resolution := self run.
	self assert: (resolution faults collect: [ :each | each kind ] as: Array) equals: #( #majorConflict ).
	self
		assert: (self textsOf: resolution)
		equals: #( 'github://o/a v1.0.0: Write `github://o/b:v2.0.0` instead of `github://o/b:v1.0.0`.' ).
	self assert: resolution resolvesOnceRepaired
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testGroupOfAnOlderFirstNumber [
	"To go back is a choice that a person makes."

	| resolution |
	self
		add: 'A'
		version: 'v1.0.0'
		baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v2.0.0''; loads: #( ''Tools'' ) ]'.
	self add: 'B' version: 'v1.0.0' baseline: 'spec package: ''B''; group: ''Tools'' with: #( ''B'' )'.
	self add: 'B' version: 'v2.0.0' baseline: 'spec package: ''B'''.
	resolution := self run.
	self
		assert: (resolution faults first repairs collect: [ :each | each text ] as: Array)
		equals: #( 'Do not ask for `Tools`: `v2.0.0` of B does not have it, and `v1.0.0` is the last one that does.' ).
	self deny: resolution resolvesOnceRepaired
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testGroupOfAnotherFirstNumber [
	"The newest version has it, and the one that is asked for does not."

	| resolution |
	self
		add: 'A'
		version: 'v1.0.0'
		baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v1.0.0''; loads: #( ''Tools'' ) ]'.
	self add: 'B' version: 'v1.0.0' baseline: 'spec package: ''B'''.
	self add: 'B' version: 'v2.0.0' baseline: 'spec package: ''B''; group: ''Tools'' with: #( ''B'' )'.
	resolution := self run.
	self
		assert: (self textsOf: resolution)
		equals: #( 'github://o/a v1.0.0: Write `github://o/b:v2.0.0` instead of `github://o/b:v1.0.0`.' ).
	self assert: resolution resolvesOnceRepaired
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testGroupOfAnotherFirstNumberMovesTheOthers [
	"C asks for the old version, and needs nothing of the new one."

	| resolution |
	self
		add: 'A'
		version: 'v1.0.0'
		baseline:
		'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v1.0.0''; loads: #( ''Tools'' ) ]; baseline: ''C'' with: [ spec repository: ''github://o/c:v1.0.0'' ]'.
	self add: 'C' version: 'v1.0.0' baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v1.0.0'' ]'.
	self add: 'B' version: 'v1.0.0' baseline: 'spec package: ''B'''.
	self add: 'B' version: 'v2.0.0' baseline: 'spec package: ''B''; group: ''Tools'' with: #( ''B'' )'.
	resolution := self run.
	self
		assertCollection: (self textsOf: resolution)
		hasSameElements: #( 'github://o/a v1.0.0: Write `github://o/b:v2.0.0` instead of `github://o/b:v1.0.0`.'
			   'github://o/c v1.0.0: Write `github://o/b:v2.0.0` instead of `github://o/b:v1.0.0`.' ).
	self assert: resolution resolvesOnceRepaired
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testNameThatTheBaselineDoesNotDeclare [
	"The branch has the same fault."

	| resolution text |
	text := 'spec package: ''A'' with: [ spec requires: #( ''Missing'' ) ]'.
	self add: 'A' version: 'v1.0.0' baseline: text.
	self add: 'A' branchWith: text.
	clones follow: 'o/a'.
	resolution := self run.
	self assert: resolution faults first kind equals: #missingGroup.
	self
		assert: (resolution faults first repairs collect: [ :each | each text ] as: Array)
		equals: #( 'Declare `Missing`, or remove this name.' ).
	self deny: resolution resolvesOnceRepaired
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testNamesInTheTextOfAnError [

	| finder |
	finder := BrkRepairFinder new.
	{
		('Undeclared variable named Settings in showSetup' -> #( #( 'Settings' ) )).
		('#declare:on: is not yet implemented' -> #( #( 'declare:' ) )).
		('ZeroDivide' -> #(  )) } do: [ :each | self assert: (finder textsNamedIn: each key) equals: each value ]
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testOpensEachRepositoryAtItsFirstAddress [
	"As when Iceberg makes the clone itself."

	(BrkRepairedSource on: source clones: clones)
		versionStringOf: 'github://o/a:v1.0.0/src';
		versionStringOf: 'github://o/a:main/src';
		versionStringOf: 'github://o/b/src'.
	self assert: clones copies asArray equals: {
		('o/a' -> 'v1.0.0').
		('o/b' -> nil) }
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testPrereleaseIsAVersion [
	"When there is no other. A first version would come before it."

	| resolution |
	self add: 'A' version: 'v1.0.0' baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:main'' ]'.
	self add: 'B' version: 'v2.0.0-alpha' baseline: 'spec package: ''B'''.
	self add: 'B' version: 'v2.0.0-beta' baseline: 'spec package: ''B'''.
	resolution := self run.
	self
		assert: (self textsOf: resolution)
		equals: #( 'github://o/a v1.0.0: Write `github://o/b:v2.0.0-beta` instead of `github://o/b:main`.' ).
	self assert: resolution resolvesOnceRepaired
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testPrereleaseIsNotNamedBesideReleases [
	"The resolver of Pharo would fail."

	| resolution |
	self add: 'A' version: 'v1.0.0' baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v2.x'' ]'.
	self add: 'B' version: 'v1.0.0' baseline: 'spec package: ''B'''.
	self add: 'B' version: 'v2.0.0-beta' baseline: 'spec package: ''B'''.
	resolution := self run.
	self
		assert: (self textsOf: resolution)
		equals: #( 'github://o/a v1.0.0: Write `github://o/b:v1.0.0` instead of `github://o/b:v2.x`.' ).
	self assert: resolution resolvesOnceRepaired
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testReadyProjectHasNoFault [

	| resolution |
	self add: 'A' version: 'v1.0.0' baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v1.0.0'' ]'.
	self add: 'B' version: 'v1.2.0' baseline: 'spec package: ''B'''.
	self add: 'B' version: 'v1.0.0' baseline: 'spec package: ''B'''.
	resolution := self run.
	self assert: resolution resolves.
	self assertEmpty: resolution faults.
	self assert: resolution needs equals: #( 'github://o/b' )
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testRemovedGroupIsGivenBack [
	"As v1.6.2 of OrderPreservingDictionary did to XMLParser."

	| resolution fault note |
	self
		add: 'A'
		version: 'v1.0.0'
		baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v1.0.0''; loads: #( ''Tools'' ) ]'.
	self add: 'B' version: 'v1.0.0' baseline: 'spec package: ''B''; group: ''Tools'' with: #( ''B'' )'.
	self add: 'B' version: 'v1.1.0' baseline: 'spec package: ''B'''.
	resolution := self run.
	self
		assert: (self textsOf: resolution)
		equals: #( 'github://o/b v1.1.0: Publish `v1.1.1` with the group `Tools`, as `v1.0.0` has it.' ).
	self assert: resolution resolvesOnceRepaired.
	fault := resolution faults first.
	note := fault asJSON at: 'note'.
	self assert: (note beginsWith: '`v1.1.0` of B removed the group `Tools`, which `v1.0.0` has.') description: [ note ].
	self assert: (fault places collect: [ :each | each at: 'version' ] as: Array) equals: #( 'v1.0.0' 'v1.0.0' )
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testRepairOfAVersionThatIsNoLongerTakenIsNotNeeded [
	"The old version of C has a fault. Then A must take the new one, which has none."

	| resolution |
	self
		add: 'A'
		version: 'v1.0.0'
		baseline:
		'spec baseline: ''C'' with: [ spec repository: ''github://o/c:v1.0.0'' ]; baseline: ''D'' with: [ spec repository: ''github://o/d:v1.0.0'' ]'.
	self add: 'D' version: 'v1.0.0' baseline: 'spec baseline: ''C'' with: [ spec repository: ''github://o/c:v2.0.0'' ]'.
	self add: 'C' version: 'v1.0.0' baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:main'' ]'.
	self add: 'C' version: 'v2.0.0' baseline: 'spec package: ''C'''.
	self add: 'B' version: 'v1.0.0' baseline: 'spec package: ''B'''.
	resolution := self run.
	self
		assert: (self textsOf: resolution)
		equals: #( 'github://o/a v1.0.0: Write `github://o/c:v2.0.0` instead of `github://o/c:v1.0.0`.' ).
	self assert: resolution faults size equals: 1.
	self assert: resolution resolvesOnceRepaired
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testRepairThatIsAlreadyOnTheBranch [
	"It counts only when the branch goes on from the version."

	self add: 'A' version: 'v1.0.0' baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:main'' ]'.
	self add: 'A' branchWith: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v1.0.0'' ]'.
	self add: 'B' version: 'v1.0.0' baseline: 'spec package: ''B'''.
	self
		assert: (self textsOf: self run)
		equals: #( 'github://o/a v1.0.0: Write `github://o/b:v1.0.0` instead of `github://o/b:main`.' ).
	clones follow: 'o/a'.
	self
		assert: (self textsOf: self run)
		equals: #( 'github://o/a v1.0.0: Publish a new version from the branch `main`, which already has the repair.' ).
	self assert: self run resolvesOnceRepaired
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testRepositoryThatCannotBeRead [
	"The others are still checked."

	| resolution |
	self
		add: 'A'
		version: 'v1.0.0'
		baseline:
		'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v1.0.0'' ]; baseline: ''C'' with: [ spec repository: ''github://o/c'' ]'.
	clones problem: 'there is no such public repository' of: 'o/b'.
	self add: 'C' version: 'v1.0.0' baseline: 'spec package: ''C'''.
	resolution := self run.
	self assert: resolution faults size equals: 2.
	self assert: resolution left size equals: 1.
	self assert: (resolution left first text includesSubstring: 'there is no such public repository').
	self deny: resolution left first repairs first canBeTried.
	self deny: resolution resolvesOnceRepaired
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testRepositoryWithoutVersionNeedsAFirstOne [

	| resolution |
	self add: 'A' version: 'v1.0.0' baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b'' ]'.
	source repository: 'github://o/b' versions: #(  ).
	self add: 'B' branchWith: 'spec package: ''B'''.
	resolution := self run.
	self assert: resolution faults size equals: 1.
	self
		assertCollection: (self textsOf: resolution)
		hasSameElements:
			#( 'github://o/b nil: Publish a first version, such as `v1.0.0`, from the branch `main`. A baseline can name only a version.'
			   'github://o/a v1.0.0: Write `github://o/b:v1.0.0` instead of `github://o/b`.' ).
	self assert: resolution resolvesOnceRepaired
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testTwoRemovedGroupsComeBackTogether [
	"No version has both."

	| resolution |
	self
		add: 'A'
		version: 'v1.0.0'
		baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:v1.0.0''; loads: #( ''G1'' ''G2'' ) ]'.
	self add: 'B' version: 'v1.0.0' baseline: 'spec package: ''B''; group: ''G1'' with: #( ''B'' )'.
	self add: 'B' version: 'v1.1.0' baseline: 'spec package: ''B''; group: ''G2'' with: #( ''B'' )'.
	self add: 'B' version: 'v1.2.0' baseline: 'spec package: ''B'''.
	resolution := self run.
	self
		assertCollection: (self textsOf: resolution)
		hasSameElements: #( 'github://o/b v1.2.0: Publish `v1.2.1` with the group `G1`, as `v1.0.0` has it.'
			   'github://o/b v1.2.0: Publish `v1.2.1` with the group `G2`, as `v1.1.0` has it.' ).
	self assert: resolution resolvesOnceRepaired
]

{ #category : 'tests' }
BrkRepairedResolutionTest >> testVersionsThatPharoDoesNotReadAreNoFirstOnes [
	"As those of Iceberg."

	| resolution |
	self add: 'A' version: 'v1.0.0' baseline: 'spec baseline: ''B'' with: [ spec repository: ''github://o/b:main'' ]'.
	source repository: 'github://o/b' versions: #(  ).
	clones hideVersionsOf: 'o/b'.
	resolution := self run.
	self assert: resolution faults first repairs size equals: 1.
	self
		assert: (resolution faults first repairs first text beginsWith: 'The repository has versions, but this Pharo does not read them.').
	self deny: resolution resolvesOnceRepaired
]

{ #category : 'private' }
BrkRepairedResolutionTest >> textsOf: aResolution [

	^ aResolution repairs collect: [ :each | each repository , ' ' , each version asString , ': ' , each text ] as: Array
]
