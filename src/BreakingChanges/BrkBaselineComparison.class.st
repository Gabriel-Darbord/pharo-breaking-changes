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
BrkBaselineComparison >> changedDependencies [
	"The names of the baselines whose place changed or is gone. The images can also differ without that, because a branch moved."

	| now |
	now := (self placesOf: new) asArray asDictionary.
	^ (self placesOf: old) asArray sorted select: [ :each | (now at: each key ifAbsent: [ nil ]) ~= each value ]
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
	"The images say what each version of the other projects has. When both loaded the same packages from the same places, there is nothing to compare."

	| losses changed |
	self hasSameDependencies ifTrue: [ ^ #(  ) ].
	losses := self publicLossesFrom: old dependencyVersion to: new dependencyVersion.
	losses ifEmpty: [ ^ #(  ) ].
	changed := self changedDependencies.
	^ { (BrkDependencyBreak new
		   name: (self descriptionOf: changed) kind: #dependency details: '';
		   losses: losses;
		   neededBy: (self packagesThatNeed: (changed collect: [ :each | each key ]));
		   yourself) }
]

{ #category : 'private' }
BrkBaselineComparison >> descriptionOf: changedPlaces [
	"In words: `Seaside3` from v3.5.x to v3.6.x."

	| now |
	changedPlaces ifEmpty: [ ^ 'A project that this one loads has another version' ].
	now := (self placesOf: new) asArray asDictionary.
	^ ', ' join: (changedPlaces collect: [ :each |
				   | name |
				   name := each key copyReplaceAll: 'BaselineOf' with: ''.
				   now
					   at: each key
					   ifPresent: [ :place |
							   '`{1}` goes from {2} to {3}' format: {
									   name.
									   (self referenceIn: each value).
									   (self referenceIn: place) } ]
					   ifAbsent: [ '`{1}` is gone' format: { name } ] ])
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
BrkBaselineComparison >> packagesThatNeed: projectNames [
	"Without the tests. When no place changed, any dependency can be the one, and then all count."

	| dependencies |
	dependencies := projectNames
		                ifEmpty: [ old dependencies ]
		                ifNotEmpty: [ old dependencies select: [ :each | projectNames includes: (each at: 'project') ] ].
	^ (dependencies flatCollect: [ :each | each at: 'neededBy' ]) reject: [ :each | old version isTestPackage: each ]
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
