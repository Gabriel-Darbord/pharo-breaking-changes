"
I am a reader that fails a number of times before it can read a package, as Pharo does at random.
"
Class {
	#name : 'BrkUnsteadyReader',
	#superclass : 'BrkVersionReader',
	#instVars : [
		'failures'
	],
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'accessing' }
BrkUnsteadyReader >> failures: aNumber [

	failures := aNumber
]

{ #category : 'initialization' }
BrkUnsteadyReader >> initialize [

	super initialize.
	failures := 0
]

{ #category : 'private' }
BrkUnsteadyReader >> readDefinitionsOf: aPackageName in: aFileReference [

	failures > 0 ifTrue: [
			failures := failures - 1.
			self error: 'The definition of a slot failed' ].
	^ super readDefinitionsOf: aPackageName in: aFileReference
]
