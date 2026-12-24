"
I am the whole comparison of two versions, from two folders to the answer. I do one step after another:

- load each version in an image of its own;
- compare the code of the packages that Pharo loaded, and the two baselines;
- say what is public;
- show each break by code that runs;
- run the old tests with the new code.

	check := BrkCheck in: workspace.
	check old: 'v1' asFileReference label: 'v1.0.0'.
	check new: 'v2' asFileReference label: 'v2.0.0'.
	check run; breaks
"
Class {
	#name : 'BrkCheck',
	#superclass : 'Object',
	#instVars : [
		'workspace',
		'oldFolder',
		'newFolder',
		'oldLabel',
		'newLabel',
		'old',
		'new',
		'comparison',
		'breaks',
		'tests',
		'problems'
	],
	#category : 'BreakingChanges-Check',
	#package : 'BreakingChanges',
	#tag : 'Check'
}

{ #category : 'instance creation' }
BrkCheck class >> in: aWorkspace [

	^ self new setWorkspace: aWorkspace
]

{ #category : 'accessing' }
BrkCheck >> breaks [

	^ breaks
]

{ #category : 'private' }
BrkCheck >> compare [

	{
		old.
		new } do: [ :each |
			each isLoaded ifFalse: [
					problems add: ('The version {1} does not load in Pharo: {2}' format: {
								 each version label.
								 each problem }) ] ].
	(old isLoaded and: [ new isLoaded ]) ifFalse: [
			comparison := BrkComparison old: old version new: new version.
			^ breaks addAll: comparison breaks ].
	comparison := BrkComparison old: (self loadedPartOf: old) new: (self loadedPartOf: new).
	breaks
		addAll: comparison breaks;
		addAll: (BrkBaselineComparison old: old new: new) breaks
]

{ #category : 'accessing' }
BrkCheck >> comparison [

	^ comparison
]

{ #category : 'private' }
BrkCheck >> loadedPartOf: aLoadedVersion [

	^ (BrkVersionReader readFolder: aLoadedVersion version folder packages: aLoadedVersion packageNames)
		  label: aLoadedVersion version label;
		  yourself
]

{ #category : 'accessing' }
BrkCheck >> new [

	^ new
]

{ #category : 'accessing' }
BrkCheck >> new: aFileReference label: aString [

	newFolder := aFileReference.
	newLabel := aString
]

{ #category : 'accessing' }
BrkCheck >> old [

	^ old
]

{ #category : 'accessing' }
BrkCheck >> old: aFileReference label: aString [

	oldFolder := aFileReference.
	oldLabel := aString
]

{ #category : 'accessing' }
BrkCheck >> problems [
	"What I could not do, in sentences. A reader must know what the answer does not cover."

	^ problems
]

{ #category : 'private' }
BrkCheck >> read: aFileReference label: aString [

	| reader version |
	reader := BrkVersionReader new.
	version := reader readFolder: aFileReference.
	reader problems do: [ :each | problems add: each asString ].
	^ version
		  label: aString;
		  yourself
]

{ #category : 'running' }
BrkCheck >> run [

	old := workspace load: (self read: oldFolder label: oldLabel) named: 'old'.
	new := workspace load: (self read: newFolder label: newLabel) named: 'new'.
	self compare.
	(old isLoaded and: [ new isLoaded ]) ifFalse: [ ^ self ].
	(BrkProver old: old new: new) prove: breaks.
	tests := BrkOldTests old: old new: new.
	tests run: workspace testSeconds.
	tests explainWith: breaks
]

{ #category : 'initialization' }
BrkCheck >> setWorkspace: aWorkspace [

	workspace := aWorkspace.
	problems := OrderedCollection new.
	breaks := OrderedCollection new
]

{ #category : 'accessing' }
BrkCheck >> tests [
	"Nil when a version did not load."

	^ tests
]
