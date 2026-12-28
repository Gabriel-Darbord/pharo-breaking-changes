"
I write answers as the worker does, for the tests that do not start it.

	BrkPaperAnswer new
		projectNamed: 'o/a' with: { BrkPaperAnswer new faultIn: 'o/a' asking: 'o/b' }
"
Class {
	#name : 'BrkPaperAnswer',
	#superclass : 'Object',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'making' }
BrkPaperAnswer >> factsIn: aRepositoryName at: aVersionName repair: aString tried: aBoolean [
	"One fault, whose repair is in the same version as its line."

	^ {
		  ('kind' -> 'unversionedReference').
		  ('text' -> ('github://o/b names no version in ' , aRepositoryName)).
		  ('chain' -> ('A > ' , aRepositoryName)).
		  ('note' -> nil).
		  ('left' -> aBoolean not).
		  ('places' -> #(  )).
		  ('repairs' -> { {
			   ('repository' -> ('github://' , aRepositoryName)).
			   ('version' -> aVersionName).
			   ('project' -> 'X').
			   ('text' -> aString).
			   ('tried' -> aBoolean) } asDictionary }) } asDictionary
]

{ #category : 'making' }
BrkPaperAnswer >> faultIn: aRepositoryName at: aVersionName [

	^ self
		  faultIn: aRepositoryName
		  at: aVersionName
		  repair: 'Write `github://o/b:v1.0.0` instead of `github://o/b`.'
		  tried: true
]

{ #category : 'making' }
BrkPaperAnswer >> faultIn: aRepositoryName at: aVersionName repair: aString tried: aBoolean [

	| line |
	line := (BrkBaselineLine in: aRepositoryName at: aVersionName)
		        path: 'src/BaselineOfX.class.st' number: 7 text: 'spec repository: ''github://o/b''';
		        role: 'asks for it';
		        yourself.
	^ BrkReadyFault
		  from: (self
			   factsIn: aRepositoryName
			   at: aVersionName
			   repair: aString
			   tried: aBoolean)
		  lines: { line }
]

{ #category : 'making' }
BrkPaperAnswer >> projectNamed: aName with: faults [

	^ (BrkReadyProject named: aName)
		  version: 'v1.0.0';
		  answer: {
			  ('resolves' -> faults isEmpty).
			  ('resolvesOnceRepaired' -> (faults noneSatisfy: [ :each | each isLeft ])).
			  ('pharo' -> #(  )) } asDictionary
		  faults: faults;
		  yourself
]
