"
Another project that this one loads is gone, or comes in another version, and has less than before. A user who loads this project also has the other one: an image holds only one version of it.

My losses are the public breaks of the other project. I am one break for all of them. I am internal in two cases:

- the baseline says that only the tests need the other project, and a user does not load the tests;
- this project no longer loads the other one at all. A user who needs it can still load it, and should name it in a baseline.

"
Class {
	#name : 'BrkDependencyBreak',
	#superclass : 'BrkBaselineBreak',
	#instVars : [
		'losses',
		'neededBy',
		'change',
		'isDropped',
		'neededByTests'
	],
	#category : 'BreakingChanges-Breaks',
	#package : 'BreakingChanges',
	#tag : 'Breaks'
}

{ #category : 'converting' }
BrkDependencyBreak >> asJSON [

	^ super asJSON
		  at: 'lost' put: (losses collect: [ :each | each subject ] as: Array);
		  yourself
]

{ #category : 'initialization' }
BrkDependencyBreak >> beDropped [

	isDropped := true.
	change := 'is gone'
]

{ #category : 'accessing' }
BrkDependencyBreak >> change: aString [
	"What happened to the project, such as `goes from v1 to v2`."

	change := aString
]

{ #category : 'explaining' }
BrkDependencyBreak >> explains: aTestResult [

	^ losses anySatisfy: [ :each | each explains: aTestResult ]
]

{ #category : 'initialization' }
BrkDependencyBreak >> initialize [

	super initialize.
	isDropped := false
]

{ #category : 'accessing' }
BrkDependencyBreak >> losses [

	^ losses
]

{ #category : 'accessing' }
BrkDependencyBreak >> losses: aCollection [

	losses := aCollection
]

{ #category : 'accessing' }
BrkDependencyBreak >> neededBy: packageNames tests: testPackageNames [
	"The packages of the compared project that need the changed one."

	neededBy := packageNames.
	neededByTests := testPackageNames
]

{ #category : 'proofs' }
BrkDependencyBreak >> questions [

	^ losses flatCollect: [ :each | each questions ]
]

{ #category : 'accessing' }
BrkDependencyBreak >> sentence [

	| rest |
	rest := losses size - 1.
	^ '`{1}` {2}. So `{3}`{4} gone' format: {
			  name.
			  change.
			  losses first subject.
			  (rest = 0
				   ifTrue: [ ' is' ]
				   ifFalse: [ ' and {1} other classes or methods are' format: { rest } ]) }
]

{ #category : 'visibility' }
BrkDependencyBreak >> visibilityIn: someRules [
	"Many baselines name a project, and no package that needs it. Then every user gets it."

	isDropped ifTrue: [ ^ BrkVisibility internal: 'a user who needs this project can still load it' ].
	neededBy ifNotEmpty: [ :names | ^ BrkVisibility public: ('the package `{1}` needs this project' format: { names first }) ].
	^ neededByTests
		  ifEmpty: [ BrkVisibility public: 'the baseline does not say which package needs this project' ]
		  ifNotEmpty: [ BrkVisibility internal: 'only the tests need this project' ]
]
