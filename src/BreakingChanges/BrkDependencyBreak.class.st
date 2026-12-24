"
Another project that this one loads is gone, or comes in another version, and has less than before. A user who loads this project also has the other one, and can call it.

My losses are the breaks of the other project. I am one break for all of them.
"
Class {
	#name : 'BrkDependencyBreak',
	#superclass : 'BrkBaselineBreak',
	#instVars : [
		'losses'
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

{ #category : 'proofs' }
BrkDependencyBreak >> questions [

	^ losses flatCollect: [ :each | each questions ]
]

{ #category : 'accessing' }
BrkDependencyBreak >> sentence [

	^ '{1}. {2} classes and methods went with that' format: {
			  name.
			  losses size }
]
