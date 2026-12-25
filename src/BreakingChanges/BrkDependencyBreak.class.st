"
Another project that this one loads is gone, or comes in another version, and has less than before. A user who loads this project also has the other one: an image holds only one version of it.

My losses are the public breaks of the other project. I am one break for all of them. I am internal when only the tests need the other project, because a user does not load the tests.
"
Class {
	#name : 'BrkDependencyBreak',
	#superclass : 'BrkBaselineBreak',
	#instVars : [
		'losses',
		'neededBy'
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

{ #category : 'explaining' }
BrkDependencyBreak >> explains: aTestResult [

	^ losses anySatisfy: [ :each | each explains: aTestResult ]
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
BrkDependencyBreak >> neededBy: packageNames [
	"The packages that need the changed project, without the tests."

	neededBy := packageNames
]

{ #category : 'proofs' }
BrkDependencyBreak >> questions [

	^ losses flatCollect: [ :each | each questions ]
]

{ #category : 'accessing' }
BrkDependencyBreak >> sentence [

	| rest |
	rest := losses size - 1.
	^ '{1}. So `{2}`{3} gone' format: {
			  name.
			  losses first subject.
			  (rest = 0
				   ifTrue: [ ' is' ]
				   ifFalse: [ ' and {1} other classes or methods are' format: { rest } ]) }
]

{ #category : 'visibility' }
BrkDependencyBreak >> visibilityIn: someRules [

	^ neededBy
		  ifEmpty: [ BrkVisibility internal: 'only the tests need this project' ]
		  ifNotEmpty: [ :names | BrkVisibility public: ('the package `{1}` needs this project' format: { names first }) ]
]
