"
I compare what the two baselines give to a user: names of groups and packages, and other projects. The baselines must be loaded, because only a run says what a baseline does in one version of Pharo.

	(BrkBaselineComparison old: loadedOld new: loadedNew) breaks
"
Class {
	#name : 'BrkBaselineComparison',
	#superclass : 'Object',
	#instVars : [
		'old',
		'new'
	],
	#category : 'BreakingChanges-Comparison',
	#package : 'BreakingChanges',
	#tag : 'Comparison'
}

{ #category : 'instance creation' }
BrkBaselineComparison class >> old: aLoadedVersion new: anotherLoadedVersion [

	^ self new setOld: aLoadedVersion new: anotherLoadedVersion
]

{ #category : 'private' }
BrkBaselineComparison >> breakOf: aDependency with: losses [

	| break users |
	users := self packagesThatNeed: aDependency.
	break := BrkDependencyBreak new
		         name: (self nameOf: aDependency) kind: #dependency details: '';
		         losses: losses;
		         neededBy: (users reject: [ :each | old version isTestPackage: each ])
		         tests: (users select: [ :each | old version isTestPackage: each ]);
		         yourself.
	new dependencies
		detect: [ :each | (each at: 'project') = (aDependency at: 'project') ]
		ifFound: [ :now | break change: (self changeFrom: aDependency to: now) ]
		ifNone: [ break beDropped ].
	^ break
]

{ #category : 'comparison' }
BrkBaselineComparison >> breaks [

	^ self nameBreaks , self contentBreaks , self dependencyBreaks
]

{ #category : 'private' }
BrkBaselineComparison >> breaksFor: names kind: aKind [

	^ names collect: [ :each |
			  BrkBaselineBreak new
				  name: each kind: aKind details: old baselineName;
				  yourself ]
]

{ #category : 'private' }
BrkBaselineComparison >> changeFrom: aDependency to: anotherDependency [
	"The place can be the same: the other project then loads another version of a third one."

	(aDependency at: 'repository') = (anotherDependency at: 'repository') ifTrue: [ ^ 'comes with other packages' ].
	^ 'goes from {1} to {2}' format: {
			  (self referenceIn: (aDependency at: 'repository')).
			  (self referenceIn: (anotherDependency at: 'repository')) }
]

{ #category : 'comparison' }
BrkBaselineComparison >> contentBreaks [
	"Only for a package that the new baseline still names. One that is gone is said once."

	| breaks |
	old baselineName = new baselineName ifFalse: [ ^ #(  ) ].
	breaks := OrderedCollection new.
	old groupContents keysAndValuesDo: [ :group :packages |
			new groupContents at: group ifPresent: [ :now |
					packages do: [ :each |
							((new declaredPackageNames includes: each) and: [ (now includes: each) not ]) ifTrue: [
								breaks add: (BrkGroupReduced new group: group package: each baseline: old baselineName) ] ] ] ].
	^ breaks
]

{ #category : 'comparison' }
BrkBaselineComparison >> dependencyBreaks [
	"The images say what each version of the other projects has. When both loaded the same packages from the same places, there is nothing to compare. Each project gets one break, for all that it lost."

	| losses |
	self hasSameDependencies ifTrue: [ ^ #(  ) ].
	losses := self publicLossesFrom: old dependencyVersion to: new dependencyVersion.
	^ ((losses groupedBy: [ :each | self dependencyWith: each packageName ]) associations collect: [ :each |
		   self breakOf: each key with: each value ]) sorted: [ :a :b | a name <= b name ]
]

{ #category : 'private' }
BrkBaselineComparison >> dependencyWith: aPackageName [
	"The project that has the package itself comes before one that loads it from elsewhere. A package that no baseline names stands for itself."

	#( 'packages' 'brings' ) do: [ :key |
		old dependencies do: [ :each | ((each at: key) includes: aPackageName) ifTrue: [ ^ each ] ] ].
	^ {
		  ('project' -> aPackageName).
		  ('repository' -> '').
		  ('neededBy' -> (old dependencies flatCollect: [ :each | each at: 'neededBy' ])) } asDictionary
]

{ #category : 'private' }
BrkBaselineComparison >> hasSameDependencies [

	^ (self placesOf: old) = (self placesOf: new) and: [ old dependencyPackageNames asSet = new dependencyPackageNames asSet ]
]

{ #category : 'private' }
BrkBaselineComparison >> nameBreaks [
	"A user loads a group and a package in the same way, so a package can become a group of the same name."

	| now |
	old baselineName = new baselineName ifFalse: [
			^ { (BrkBaselineBreak new
				   name: old baselineName kind: #baseline details: old baselineName;
				   yourself) } ].
	now := new groupNames , new declaredPackageNames.
	^ (self breaksFor: (old groupNames copyWithoutAll: now) kind: #group)
	  , (self breaksFor: ((old declaredPackageNames copyWithoutAll: now) copyWithoutAll: old groupNames) kind: #package)
]

{ #category : 'private' }
BrkBaselineComparison >> nameOf: aDependency [

	^ (aDependency at: 'project') copyReplaceAll: 'BaselineOf' with: ''
]

{ #category : 'private' }
BrkBaselineComparison >> packagesThatNeed: aDependency [
	"A baseline can load one project under several names, such as `Seaside3` and `Seaside3-JQuery`, and each package needs one of them."

	| same |
	same := old dependencies select: [ :each | (each at: 'project') = (aDependency at: 'project') ].
	^ ((same copyWith: aDependency) flatCollect: [ :each | each at: 'neededBy' ]) asSet sorted
]

{ #category : 'private' }
BrkBaselineComparison >> placesOf: aLoadedVersion [

	^ aLoadedVersion dependencies collect: [ :each | (each at: 'project') -> (each at: 'repository') ] as: Set
]

{ #category : 'private' }
BrkBaselineComparison >> publicLossesFrom: aVersion to: anotherVersion [

	| rules |
	rules := BrkVisibilityRules version: aVersion settings: BrkSettings new.
	^ (BrkComparison old: aVersion new: anotherVersion) breaks select: [ :each |
		  (#( 'class-removed' 'method-removed' ) includes: each kind) and: [ (each visibilityIn: rules) isPublic ] ]
]

{ #category : 'private' }
BrkBaselineComparison >> referenceIn: aRepositoryDescription [
	"`v8` in `github://ba-st/Buoy:v8/source`"

	| parts |
	parts := aRepositoryDescription copyAfter: $:.
	(parts includes: $:) ifFalse: [ ^ aRepositoryDescription ].
	parts := parts copyAfter: $:.
	^ (parts includes: $/)
		  ifTrue: [ parts copyUpToLast: $/ ]
		  ifFalse: [ parts ]
]

{ #category : 'initialization' }
BrkBaselineComparison >> setOld: aLoadedVersion new: anotherLoadedVersion [

	old := aLoadedVersion.
	new := anotherLoadedVersion
]
