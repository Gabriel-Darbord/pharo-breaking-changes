"
I am a version number with three parts, as Semantic Versioning defines it. A level is #patch, #minor or #major.

Before 1.0.0, users expect a break when the second number changes, so a break asks only for that.

	((BrkVersionNumber from: 'v1.4.2') next: #minor) asString ""'v1.5.0'""
	((BrkVersionNumber from: 'v0.4.2') next: #major) asString ""'v0.5.0'""
"
Class {
	#name : 'BrkVersionNumber',
	#superclass : 'Object',
	#instVars : [
		'prefix',
		'numbers'
	],
	#category : 'BreakingChanges-Answer',
	#package : 'BreakingChanges',
	#tag : 'Answer'
}

{ #category : 'instance creation' }
BrkVersionNumber class >> from: aString [
	"Nil when the text is not a version number. What follows the numbers, as in `v2.0.0-beta`, is not used."

	| digits prefix parts |
	digits := aString findFirst: [ :each | each isDigit ].
	digits = 0 ifTrue: [ ^ nil ].
	prefix := aString first: digits - 1.
	(#( '' 'v' 'V' ) includes: prefix) ifFalse: [ ^ nil ].
	parts := '.' split: ((aString allButFirst: digits - 1) copyUpTo: $-).
	(parts size between: 1 and: 4) ifFalse: [ ^ nil ].
	(parts allSatisfy: [ :each | each isNotEmpty and: [ each allSatisfy: [ :character | character isDigit ] ] ]) ifFalse: [ ^ nil ].
	^ self prefix: prefix numbers: ((parts collect: [ :each | each asInteger ]) , #( 0 0 ) first: 3)
]

{ #category : 'accessing' }
BrkVersionNumber class >> levels [
	"From the smallest to the biggest."

	^ #( #patch #minor #major )
]

{ #category : 'instance creation' }
BrkVersionNumber class >> prefix: aString numbers: aCollection [

	^ self new setPrefix: aString numbers: aCollection
]

{ #category : 'converting' }
BrkVersionNumber >> asString [

	^ prefix , ('.' join: (numbers collect: [ :each | each asString ]))
]

{ #category : 'testing' }
BrkVersionNumber >> isBefore: aVersionNumber [

	1 to: 3 do: [ :each |
		(numbers at: each) = (aVersionNumber numbers at: each) ifFalse: [ ^ (numbers at: each) < (aVersionNumber numbers at: each) ] ].
	^ false
]

{ #category : 'testing' }
BrkVersionNumber >> isBeforeOne [

	^ numbers first = 0
]

{ #category : 'accessing' }
BrkVersionNumber >> levelTo: aVersionNumber [
	"What the step to a later version promises to a user. It has no meaning for an earlier one: see `isBefore:`."

	| changed |
	changed := (1 to: 3) detect: [ :each | (numbers at: each) ~= (aVersionNumber numbers at: each) ] ifNone: [ 3 ].
	^ self class levels reversed detect: [ :each | (self partFor: each) >= changed ] ifNone: [ #patch ]
]

{ #category : 'accessing' }
BrkVersionNumber >> next: aLevel [
	"The smallest number that is honest about a change of this level."

	| part |
	part := self partFor: aLevel.
	^ self class prefix: prefix numbers: (numbers withIndexCollect: [ :each :index |
				   index = part
					   ifTrue: [ each + 1 ]
					   ifFalse: [
							   index < part
								   ifTrue: [ each ]
								   ifFalse: [ 0 ] ] ])
]

{ #category : 'accessing' }
BrkVersionNumber >> numbers [

	^ numbers
]

{ #category : 'accessing' }
BrkVersionNumber >> partFor: aLevel [
	"The index of the number that changes for a change of this level."

	| index |
	index := 4 - (self class levels indexOf: aLevel).
	^ self isBeforeOne
		  ifTrue: [ index + 1 min: 3 ]
		  ifFalse: [ index ]
]

{ #category : 'printing' }
BrkVersionNumber >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self asString;
		nextPut: $)
]

{ #category : 'initialization' }
BrkVersionNumber >> setPrefix: aString numbers: aCollection [

	prefix := aString.
	numbers := aCollection asArray
]
