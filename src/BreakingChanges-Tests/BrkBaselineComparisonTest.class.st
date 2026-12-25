Class {
	#name : 'BrkBaselineComparisonTest',
	#superclass : 'TestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'private' }
BrkBaselineComparisonTest >> dependencyAt: aTag neededBy: packageNames [

	^ { {
		  ('name' -> 'Clock').
		  ('project' -> 'BaselineOfClock').
		  ('repository' -> ('github://someone/Clock:{1}/src' format: { aTag })).
		  ('neededBy' -> packageNames) } asDictionary }
]

{ #category : 'private' }
BrkBaselineComparisonTest >> dependencyBreakNeededBy: packageNames [
	"The other project had a class, and has it no more."

	| old new |
	old := self version: { ('Core' -> #( 'Counter' )) } dependencies: (self dependencyAt: 'v1' neededBy: packageNames).
	new := self version: { ('Core' -> #( 'Counter' )) } dependencies: (self dependencyAt: 'v2' neededBy: packageNames).
	old dependencyVersion: (BrkVersionBuilder new
			 class: #Clock;
			 version).
	^ (BrkBaselineComparison old: old new: new) breaks
]

{ #category : 'private' }
BrkBaselineComparisonTest >> sentencesFrom: aVersion to: anotherVersion [

	^ (BrkBaselineComparison old: aVersion new: anotherVersion) breaks collect: [ :each | each sentence ] as: Array
]

{ #category : 'tests' }
BrkBaselineComparisonTest >> testDependencyOfTheTestsIsInternal [

	self deny: ((self dependencyBreakNeededBy: #( 'Counter-Tests' )) first visibilityIn: nil) isPublic
]

{ #category : 'tests' }
BrkBaselineComparisonTest >> testDependencyThatLosesAClass [

	| breaks |
	breaks := self dependencyBreakNeededBy: #( 'Counter' ).
	self assert: breaks size equals: 1.
	self assert: breaks first sentence equals: '`Clock` goes from v1 to v2. So `Clock` is gone'.
	self assert: (breaks first visibilityIn: nil) isPublic
]

{ #category : 'tests' }
BrkBaselineComparisonTest >> testDependencyThatLosesNothingIsNoBreak [

	self assertEmpty: (self
			 sentencesFrom: (self version: #(  ) dependencies: (self dependencyAt: 'v1' neededBy: #( 'Counter' )))
			 to: (self version: #(  ) dependencies: (self dependencyAt: 'v2' neededBy: #( 'Counter' ))))
]

{ #category : 'tests' }
BrkBaselineComparisonTest >> testGroupRemoved [

	self
		assert: (self
				 sentencesFrom: (self version: {
							  ('Core' -> #( 'Counter' )).
							  ('All' -> #( 'Counter' )) })
				 to: (self version: { ('Core' -> #( 'Counter' )) }))
		equals: #( 'The baseline no longer has the group `All`' )
]

{ #category : 'tests' }
BrkBaselineComparisonTest >> testGroupThatLoadsLess [

	self
		assert: (self sentencesFrom: (self version: { ('Core' -> #( 'Counter' 'Counter-UI' )) }) to: (self version: {
						  ('Core' -> #( 'Counter' )).
						  ('UI' -> #( 'Counter-UI' )) }))
		equals: #( 'The group `Core` no longer loads the package `Counter-UI`' )
]

{ #category : 'tests' }
BrkBaselineComparisonTest >> testLoadLost [

	| old new break |
	old := self version: #(  ).
	new := self version: #(  ).
	new version sourceFolder: FileSystem memory root.
	new problem: 'Instance of Counter did not understand #add'.
	break := BrkLoadLost old: old new: new.
	self assert: break isCertain.
	self
		assert: break sentence
		equals: 'The project no longer loads in this version of Pharo: Instance of Counter did not understand #add'
]

{ #category : 'tests' }
BrkBaselineComparisonTest >> testLoadLostToTheNetworkIsPossible [

	| new |
	new := self version: #(  ).
	new problem: 'LGit_GIT_ERROR: failed to resolve address for github.com'.
	self assert: (BrkLoadLost old: (self version: #(  )) new: new) isPossible
]

{ #category : 'tests' }
BrkBaselineComparisonTest >> testPackageRemoved [

	self
		assert: (self
				 sentencesFrom: (self version: { ('Core' -> #( 'Counter' 'Counter-UI' )) })
				 to: (self version: { ('Core' -> #( 'Counter' )) }))
		equals: #( 'The baseline no longer has the package `Counter-UI`' )
]

{ #category : 'tests' }
BrkBaselineComparisonTest >> testPackageThatIsNowAGroupIsNoBreak [

	self assertEmpty: (self sentencesFrom: (self version: { ('Core' -> #( 'Counter' )) }) to: (self version: {
					  ('Core' -> #( 'Counter-Model' )).
					  ('Counter' -> #( 'Counter-Model' )) }))
]

{ #category : 'tests' }
BrkBaselineComparisonTest >> testSameBaseline [

	self assertEmpty:
		(self sentencesFrom: (self version: { ('Core' -> #( 'Counter' )) }) to: (self version: { ('Core' -> #( 'Counter' )) }))
]

{ #category : 'private' }
BrkBaselineComparisonTest >> version: associations [

	^ self version: associations dependencies: #(  )
]

{ #category : 'private' }
BrkBaselineComparisonTest >> version: associations dependencies: aCollection [

	^ (BrkPaperVersion of: BrkVersionBuilder new version)
		  groups: associations dependencies: aCollection;
		  dependencyVersion: BrkVersionBuilder new version;
		  yourself
]
