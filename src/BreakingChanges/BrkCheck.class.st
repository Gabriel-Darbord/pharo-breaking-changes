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
	check run; certainBreaks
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
		'problems',
		'settings',
		'advice',
		'progress'
	],
	#category : 'BreakingChanges-Check',
	#package : 'BreakingChanges',
	#tag : 'Check'
}

{ #category : 'instance creation' }
BrkCheck class >> in: aWorkspace [

	^ self new setWorkspace: aWorkspace
]

{ #category : 'answer' }
BrkCheck >> additions [
	"The names of the new classes and methods."

	^ comparison added
]

{ #category : 'answer' }
BrkCheck >> advice [

	^ advice ifNil: [ advice := BrkAdvice for: self ]
]

{ #category : 'answer' }
BrkCheck >> behaviourChanges [

	^ tests ifNil: [ #(  ) ] ifNotNil: [ tests behaviourChanges ]
]

{ #category : 'accessing' }
BrkCheck >> breaks [

	^ breaks
]

{ #category : 'answer' }
BrkCheck >> certainBreaks [
	"Of something public. Each of them has a proof."

	^ breaks select: [ :each | each isPublic and: [ each isCertain ] ]
]

{ #category : 'running' }
BrkCheck >> compare [

	self isComplete ifFalse: [
			comparison := BrkComparison old: old version new: new version.
			breaks addAll: comparison breaks.
			old isLoaded ifTrue: [ breaks add: (BrkLoadLost old: old new: new) ].
			^ self ].
	comparison := BrkComparison old: (self loadedPartOf: old) new: (self loadedPartOf: new).
	breaks
		addAll: comparison breaks;
		addAll: (BrkBaselineComparison old: old new: new) breaks
]

{ #category : 'accessing' }
BrkCheck >> comparison [

	^ comparison
]

{ #category : 'answer' }
BrkCheck >> deprecations [

	^ comparison deprecations
]

{ #category : 'private' }
BrkCheck >> explainTests [
	"The tests also find a kind of break that no file shows."

	tests explainWith: breaks.
	breaks addAll: tests requiredMessages.
	self sayWhatIsPublic.
	tests explainWith: breaks
]

{ #category : 'answer' }
BrkCheck >> harmlessCount [
	"How many pieces are gone from the files, but not for a user."

	^ breaks count: [ :each | each isHarmless ]
]

{ #category : 'answer' }
BrkCheck >> internalBreaks [
	"A user who reads private code can still meet them."

	^ breaks select: [ :each | each isPublic not and: [ each isHarmless not ] ]
]

{ #category : 'testing' }
BrkCheck >> isComplete [
	"Without both images, nothing can be shown."

	^ old isLoaded and: [ new isLoaded ]
]

{ #category : 'running' }
BrkCheck >> loadBoth [
	"The new version can say more about itself than the old one could."

	settings := BrkSettings readFolder: newFolder.
	workspace useSettings: settings.
	progress value: 'Load ' , oldLabel.
	old := workspace load: (self read: oldFolder label: oldLabel) named: 'old' with: nil.
	progress value: 'Load ' , newLabel.
	new := workspace
		       load: (self read: newFolder label: newLabel)
		       named: 'new'
		       with: (old isLoaded ifTrue: [ old loadedNames , old packageNames ]).
	{
		old.
		new } do: [ :each | self noteProblemOf: each ]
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
BrkCheck >> newLabel [

	^ newLabel
]

{ #category : 'private' }
BrkCheck >> noteProblemOf: aLoadedVersion [

	aLoadedVersion warning ifNotNil: [ :warning | problems add: warning ].
	aLoadedVersion isLoaded ifTrue: [ ^ self ].
	problems add: ('The version {1} does not load in this Pharo: {2}' format: {
				 aLoadedVersion version label.
				 aLoadedVersion problem })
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
BrkCheck >> oldLabel [

	^ oldLabel
]

{ #category : 'answer' }
BrkCheck >> possibleBreaks [

	^ breaks select: [ :each | each isPublic and: [ each isPossible ] ]
]

{ #category : 'accessing' }
BrkCheck >> problems [
	"What I could not do, in sentences. A reader must know what the answer does not cover."

	^ problems
]

{ #category : 'initialization' }
BrkCheck >> progress: aBlock [
	"The block gets a sentence before each step. A comparison takes minutes."

	progress := aBlock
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

{ #category : 'answer' }
BrkCheck >> rewrites [
	"The replacements that Pharo can make by itself, each once."

	| replacements patterns |
	patterns := Set new.
	replacements := (self certainBreaks , self possibleBreaks collect: [ :each | each replacement ]) select: [ :each |
		                each isNotNil and: [ each isAutomatic ] ].
	^ replacements select: [ :each |
			  | isNew |
			  isNew := (patterns includes: each pattern) not.
			  patterns add: each pattern.
			  isNew ]
]

{ #category : 'running' }
BrkCheck >> run [

	self loadBoth.
	self compare.
	self sayWhatIsPublic.
	self isComplete ifFalse: [ ^ self ].
	progress value: ('Look for code that shows each break. Candidates: {1}' format: { breaks size }).
	(BrkProver old: old new: new) prove: breaks.
	progress value: 'Run the old tests with the new code'.
	tests := BrkOldTests old: old new: new.
	tests run: workspace testSeconds.
	self explainTests
]

{ #category : 'running' }
BrkCheck >> sayWhatIsPublic [

	| rules |
	rules := BrkVisibilityRules version: comparison old settings: settings.
	breaks do: [ :each | each visibility: (each visibilityIn: rules) ]
]

{ #category : 'initialization' }
BrkCheck >> setWorkspace: aWorkspace [

	workspace := aWorkspace.
	problems := OrderedCollection new.
	breaks := OrderedCollection new.
	progress := [ :text |  ]
]

{ #category : 'accessing' }
BrkCheck >> settings [

	^ settings
]

{ #category : 'accessing' }
BrkCheck >> tests [
	"Nil when a version did not load."

	^ tests
]

{ #category : 'accessing' }
BrkCheck >> workspace [

	^ workspace
]
