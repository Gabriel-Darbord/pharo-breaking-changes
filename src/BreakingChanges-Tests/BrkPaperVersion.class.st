"
I stand for a loaded version in a test. The test says what the image would answer.

	(BrkPaperVersion of: version) groups: { 'Core' -> #( 'Counter' ) } dependencies: #(  )
"
Class {
	#name : 'BrkPaperVersion',
	#superclass : 'BrkLoadedVersion',
	#instVars : [
		'dependencyVersion',
		'refusal'
	],
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'instance creation' }
BrkPaperVersion class >> of: aVersion [

	^ self new setVersion: aVersion
]

{ #category : 'accessing' }
BrkPaperVersion >> baselineName [

	^ 'Counter'
]

{ #category : 'accessing' }
BrkPaperVersion >> dependencyVersion [

	^ dependencyVersion
]

{ #category : 'accessing' }
BrkPaperVersion >> dependencyVersion: aVersion [

	dependencyVersion := aVersion
]

{ #category : 'loading' }
BrkPaperVersion >> describe [
	"There is no image to ask."
]

{ #category : 'accessing' }
BrkPaperVersion >> groups: associations dependencies: aCollection [
	"The packages of the project are all that the groups bring."

	facts
		at: 'groups' put: (associations collect: [ :each | each key ]);
		at: 'contents' put: associations asDictionary;
		at: 'packages' put: (associations flatCollect: [ :each | each value ]) asSet asArray;
		at: 'dependencies' put: aCollection
]

{ #category : 'testing' }
BrkPaperVersion >> isLoaded [

	^ problem isNil
]

{ #category : 'loading' }
BrkPaperVersion >> loadNames: names withClones: aFileReference [

	loadedNames := names.
	problem := refusal value: names value: aFileReference
]

{ #category : 'accessing' }
BrkPaperVersion >> problem: aString [

	problem := aString.
	loadedNames := #( 'default' ).
	loadRun := BrkRun status: 1 log: aString
]

{ #category : 'accessing' }
BrkPaperVersion >> refuse: aBlock [
	"The block gets the names and the clones of a load, and answers its problem or nil."

	refusal := aBlock
]

{ #category : 'initialization' }
BrkPaperVersion >> setVersion: aVersion [

	version := aVersion.
	name := 'paper'.
	facts := Dictionary new
]

{ #category : 'initialization' }
BrkPaperVersion >> workspace: aWorkspace [

	workspace := aWorkspace
]
