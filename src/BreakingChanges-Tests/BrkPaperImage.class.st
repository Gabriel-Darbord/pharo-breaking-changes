"
I stand for a `BrkImage` with the worker. For each project I have the block that does its work.

	BrkPaperImage new
		at: 'o/a' do: [ :job | BrkRun status: 137 log: '' ]
"
Class {
	#name : 'BrkPaperImage',
	#superclass : 'Object',
	#instVars : [
		'answers'
	],
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'accessing' }
BrkPaperImage >> at: aName do: aBlock [
	"The block gets the job, and answers the run."

	answers at: (aName copyReplaceAll: '/' with: '__') put: aBlock
]

{ #category : 'initialization' }
BrkPaperImage >> initialize [

	super initialize.
	answers := Dictionary new
]

{ #category : 'running' }
BrkPaperImage >> run: aScript named: aName for: seconds [

	| file |
	file := (aScript copyAfter: $') copyUpTo: $'.
	^ (answers at: aName) value: (STONJSON fromString: file asFileReference contents)
]
