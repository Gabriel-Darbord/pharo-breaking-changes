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
	"In words: `Seaside3` from v3.5.x to v3.6.x."

	| before now changed |
	before := (self placesOf: old) asArray asDictionary.
	now := (self placesOf: new) asArray asDictionary.
	changed := OrderedCollection new.
	before associations sorted do: [ :each |
			| name place |
			name := each key copyReplaceAll: 'BaselineOf' with: ''.
			place := now at: each key ifAbsent: [ nil ].
			place ifNil: [ changed add: ('`{1}` is gone' format: { name }) ].
			(place isNil or: [ place = each value ]) ifFalse: [
					changed add: ('`{1}` goes from {2} to {3}' format: {
								 name.
								 (self referenceIn: each value).
								 (self referenceIn: place) }) ] ].
	^ changed ifEmpty: [ 'A project that this one loads has another version' ] ifNotEmpty: [ ', ' join: changed ]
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

{ #category : 'private' }
BrkBaselineComparison >> dependencyBreaks [
	"The images say what each version of the other projects has. When both loaded the same packages from the same places, there is nothing to compare."

	| losses |
	self hasSameDependencies ifTrue: [ ^ #(  ) ].
	losses := (BrkComparison old: old dependencyVersion new: new dependencyVersion) breaks select: [ :each |
		          #( 'class-removed' 'method-removed' ) includes: each kind ].
	losses ifEmpty: [ ^ #(  ) ].
	^ { (BrkDependencyBreak new
		   name: self changedDependencies kind: #dependency details: '';
		   losses: losses;
		   yourself) }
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
BrkBaselineComparison >> placesOf: aLoadedVersion [

	^ aLoadedVersion dependencies collect: [ :each | (each at: 'project') -> (each at: 'repository') ] as: Set
]

{ #category : 'private' }
BrkBaselineComparison >> referenceIn: aRepositoryDescription [
	"`v8` in `github://ba-st/Buoy:v8/source`"

	| parts |
	parts := aRepositoryDescription copyAfter: $:.
	^ (parts includes: $:)
		  ifTrue: [ parts copyAfter: $: ]
		  ifFalse: [ aRepositoryDescription ]
]

{ #category : 'initialization' }
BrkBaselineComparison >> setOld: aLoadedVersion new: anotherLoadedVersion [

	old := aLoadedVersion.
	new := anotherLoadedVersion
]
