"
I take the problems that a source of repositories reports, and keep none. A `BrkRepairFinder` reads many versions of a baseline to compare them, and one that cannot be read says nothing about the project.
"
Class {
	#name : 'BrkNoReport',
	#superclass : 'Object',
	#category : 'BreakingChanges-Resolver',
	#package : 'BreakingChanges-Resolver'
}

{ #category : 'resolver' }
BrkNoReport >> error: aKind text: aString [

	^ nil
]

{ #category : 'resolver' }
BrkNoReport >> severity: aSeverity kind: aKind text: aString [

	^ nil
]

{ #category : 'resolver' }
BrkNoReport >> warning: aKind text: aString [

	^ nil
]
