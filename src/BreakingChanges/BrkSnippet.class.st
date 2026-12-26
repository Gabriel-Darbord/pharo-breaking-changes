"
I am a few lines of code as a user could write them. My origin says where they come from: a test, an example, the documentation, or a question that the tool asks.

I show a break when I work with the old version and fail with the new one:

	(BrkSnippet code: 'Counter new increment' origin: 'the test CounterTest>>#testIncrement') showsBreak
"
Class {
	#name : 'BrkSnippet',
	#superclass : 'Object',
	#instVars : [
		'code',
		'origin',
		'oldRun',
		'newRun',
		'expected'
	],
	#category : 'BreakingChanges-Breaks',
	#package : 'BreakingChanges',
	#tag : 'Breaks'
}

{ #category : 'instance creation' }
BrkSnippet class >> code: aString origin: anOrigin [

	^ self new setCode: aString origin: anOrigin
]

{ #category : 'instance creation' }
BrkSnippet class >> question: aString [
	"A snippet that runs nothing of the project, and whose assertion fails when something is gone."

	^ self question: aString expecting: #( 'Assertion failed' )
]

{ #category : 'instance creation' }
BrkSnippet class >> question: aString expecting: someStrings [
	"The loss is shown only when the error holds one of these texts."

	^ (self code: aString origin: 'a question that this tool asks')
		  expected: someStrings;
		  yourself
]

{ #category : 'converting' }
BrkSnippet >> asJSON [

	^ OrderedDictionary new
		  at: 'code' put: code;
		  at: 'origin' put: origin;
		  at: 'message' put: self message;
		  yourself
]

{ #category : 'accessing' }
BrkSnippet >> code [

	^ code
]

{ #category : 'accessing' }
BrkSnippet >> expected [
	"Parts of the error that shows the break, when I know them. The error of a use is known to the break."

	^ expected
]

{ #category : 'accessing' }
BrkSnippet >> expected: someStrings [

	expected := someStrings
]

{ #category : 'testing' }
BrkSnippet >> expectsMessage: aString [
	"An image can also fail for a reason of its own, such as a port that another program uses."

	^ expected anySatisfy: [ :each | aString includesSubstring: each ]
]

{ #category : 'testing' }
BrkSnippet >> isQuestion [

	^ expected isNotNil
]

{ #category : 'accessing' }
BrkSnippet >> message [
	"What the new version says."

	^ newRun ifNil: [ '' ] ifNotNil: [ newRun message ]
]

{ #category : 'accessing' }
BrkSnippet >> newRun [

	^ newRun
]

{ #category : 'accessing' }
BrkSnippet >> newRun: aRun [

	newRun := aRun
]

{ #category : 'accessing' }
BrkSnippet >> oldRun [
	"How I ended with the old version, or nil when I did not run."

	^ oldRun
]

{ #category : 'accessing' }
BrkSnippet >> oldRun: aRun [

	oldRun := aRun
]

{ #category : 'accessing' }
BrkSnippet >> origin [

	^ origin
]

{ #category : 'printing' }
BrkSnippet >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: code;
		nextPut: $)
]

{ #category : 'converting' }
BrkSnippet >> script [
	"I am run as a file. An exclamation mark ends a piece of such a file, unless there are two."

	^ code copyReplaceAll: '!' with: '!!'
]

{ #category : 'initialization' }
BrkSnippet >> setCode: aString origin: anOrigin [

	code := aString withUnixLineEndings.
	origin := anOrigin
]

{ #category : 'testing' }
BrkSnippet >> showsBreak [

	^ self worksWithOld and: [ newRun isNotNil and: [ newRun failed ] ]
]

{ #category : 'testing' }
BrkSnippet >> worksWithBoth [

	^ self worksWithOld and: [ newRun isNotNil and: [ newRun succeeded ] ]
]

{ #category : 'testing' }
BrkSnippet >> worksWithOld [

	^ oldRun isNotNil and: [ oldRun succeeded ]
]
