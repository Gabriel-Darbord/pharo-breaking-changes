"
I test how a version and a baseline are chosen, and what an answer means.
"
Class {
	#name : 'BrkReadyProjectTest',
	#superclass : 'TestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'private' }
BrkReadyProjectTest >> baselineOf: aName among: paths [

	^ (BrkReadyProject named: aName)
		  chooseBaselineAmong: paths;
		  baselineName
]

{ #category : 'tests' }
BrkReadyProjectTest >> testBaselineWithTheNameOfTheRepository [

	self
		assert: (self
			 baselineOf: 'o/counter'
			 among: #( 'src/BaselineOfC/BaselineOfC.class.st' 'src/BaselineOfCounter/BaselineOfCounter.class.st' ))
		equals: 'Counter'.
	self
		assert: (self baselineOf: 'o/other' among: #( 'BaselineOfCounterUI.package/BaselineOfCounterUI.class/properties.json'
			    'BaselineOfCounter.package/BaselineOfCounter.class/properties.json' ))
		equals: 'Counter'
]

{ #category : 'tests' }
BrkReadyProjectTest >> testJobHasTheFolderOfThePackages [

	| project |
	project := BrkReadyProject named: 'o/a'.
	project chooseBaselineAmong: #( 'code/src/BaselineOfA/BaselineOfA.class.st' ).
	self assert: (project job at: 'folder') equals: 'code/src'.
	project chooseBaselineAmong: #( 'BaselineOfA/BaselineOfA.class.st' ).
	self deny: (project job includesKey: 'folder')
]

{ #category : 'tests' }
BrkReadyProjectTest >> testNewestVersion [

	| project |
	project := BrkReadyProject named: 'o/a'.
	{
		(#( 'v1.9.0' 'v1.10.0' 'v1.2.0' ) -> 'v1.10.0').
		(#( 'v1.0.0' 'v2.0.0-beta' '3.0' ) -> 'v1.0.0').
		(#( '1.0' 'v1.02' 'latest' ) -> 'v1.02').
		(#( 'v2.0.0-beta.9' 'v2.0.0-beta.10' 'old-1' ) -> 'v2.0.0-beta.10').
		(#( '10062019' 'v3' 'old' ) -> nil).
		(#(  ) -> nil) } do: [ :each | self assert: (project newestVersionAmong: each key) equals: each value ]
]

{ #category : 'tests' }
BrkReadyProjectTest >> testProjectWithoutBaselineHasAProblem [

	| project |
	project := BrkReadyProject named: 'o/a'.
	project version: 'v1.0.0'.
	project chooseBaselineAmong: #( 'README.md' 'src/A/A.class.st' ).
	self assert: project state equals: #unknown.
	self assert: project problem equals: 'It has no baseline'
]

{ #category : 'tests' }
BrkReadyProjectTest >> testRefusesWhatIsNoRepository [
	"The name is also a folder, and `..` is another one."

	#( 'Moose' 'https://github.com/o/a' 'o/a;b' 'o/' '../..' 'o/..' './a' ) do: [ :each |
		self should: [ BrkReadyProject named: each ] raise: BrkError ].
	self assert: (BrkReadyProject named: 'o/a..b.github.io') name equals: 'o/a..b.github.io'
]

{ #category : 'tests' }
BrkReadyProjectTest >> testState [

	| paper |
	paper := BrkPaperAnswer new.
	self assert: (BrkReadyProject named: 'o/a') state equals: #unversioned.
	self assert: (paper projectNamed: 'o/a' with: #(  )) state equals: #ready.
	self assert: (paper projectNamed: 'o/a' with: { (paper faultIn: 'o/a' at: 'v1.0.0') }) state equals: #repairable.
	self
		assert: (paper projectNamed: 'o/a' with: { (paper
			  faultIn: 'o/a'
			  at: 'v1.0.0'
			  repair: 'Think.'
			  tried: false) }) state
		equals: #undecided
]

{ #category : 'tests' }
BrkReadyProjectTest >> testTheSameRepairCountsOnce [

	| paper project |
	paper := BrkPaperAnswer new.
	project := paper projectNamed: 'o/a' with: {
		           (paper faultIn: 'o/a' at: 'v1.0.0').
		           (paper faultIn: 'o/a' at: 'v1.0.0').
		           (paper faultIn: 'o/c' at: 'v1.0.0') }.
	self assert: (project repairs collect: [ :each | each place ] as: Array) equals: #( 'o/a v1.0.0' 'o/c v1.0.0' )
]
