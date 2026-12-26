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
		'numbers',
		'suffix',
		'revision'
	],
	#category : 'BreakingChanges-Answer',
	#package : 'BreakingChanges',
	#tag : 'Answer'
}

{ #category : 'instance creation' }
BrkVersionNumber class >> from: aString [
	"Nil when the text is not a version number. A fourth number, and what follows the numbers as in `v2.0.0-beta`, only say which of two versions comes first."

	| digits prefix parts numbers |
	digits := aString findFirst: [ :each | each isDigit ].
	digits = 0 ifTrue: [ ^ nil ].
	prefix := aString first: digits - 1.
	(#( '' 'v' 'V' ) includes: prefix) ifFalse: [ ^ nil ].
	parts := '.' split: ((aString allButFirst: digits - 1) copyUpTo: $-).
	(parts size between: 1 and: 4) ifFalse: [ ^ nil ].
	(parts allSatisfy: [ :each | each isNotEmpty and: [ each allSatisfy: [ :character | character isDigit ] ] ]) ifFalse: [ ^ nil ].
	numbers := (parts collect: [ :each | each asInteger ]) , #( 0 0 0 ).
	^ (self prefix: prefix numbers: (numbers first: 3))
		  setRevision: numbers fourth suffix: (aString copyAfter: $-);
		  yourself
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

{ #category : 'accessing' }
BrkVersionNumber >> allNumbers [

	^ numbers copyWith: revision
]

{ #category : 'converting' }
BrkVersionNumber >> asString [

	^ prefix , ('.' join: (numbers collect: [ :each | each asString ]))
]

{ #category : 'private' }
BrkVersionNumber >> compare: aCollection with: anotherCollection [
	"Whether the first difference is in favour of the first collection, or nil when one is the start of the other."

	1 to: (aCollection size min: anotherCollection size) do: [ :index |
		(aCollection at: index) = (anotherCollection at: index) ifFalse: [ ^ (aCollection at: index) > (anotherCollection at: index) ] ].
	^ nil
]

{ #category : 'testing' }
BrkVersionNumber >> isAfter: aVersionNumber [
	"The order of Semantic Versioning. The prefix does not count: `1.4.0` and `v1.4.0` are the same version."

	^ (self compare: self allNumbers with: aVersionNumber allNumbers)
		  ifNil: [ self isSuffixAfter: aVersionNumber suffix ]
		  ifNotNil: [ :isAfter | isAfter ]
]

{ #category : 'testing' }
BrkVersionNumber >> isBeforeOne [

	^ numbers first = 0
]

{ #category : 'private' }
BrkVersionNumber >> isSuffixAfter: aString [
	"`v2.0.0` comes after `v2.0.0-beta`, and `v2.0.0-beta.10` after `v2.0.0-beta.9`."

	suffix = aString ifTrue: [ ^ false ].
	suffix ifEmpty: [ ^ true ].
	aString ifEmpty: [ ^ false ].
	^ (self compare: (self sortKeysOf: suffix) with: (self sortKeysOf: aString)) ifNil: [ suffix size > aString size ]
]

{ #category : 'accessing' }
BrkVersionNumber >> levelTo: aVersionNumber [
	"What the step to a later version promises to a user. It has no meaning for an earlier one: see `isAfter:`."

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
	numbers := aCollection asArray.
	self setRevision: 0 suffix: ''
]

{ #category : 'initialization' }
BrkVersionNumber >> setRevision: anInteger suffix: aString [

	revision := anInteger.
	suffix := aString
]

{ #category : 'private' }
BrkVersionNumber >> sortKeysOf: aString [
	"The parts between the points, as texts in the right order: numbers by their value, and before words."

	^ ('.' split: aString) collect: [ :each |
			  (each isNotEmpty and: [ each allSatisfy: [ :character | character isDigit ] ])
				  ifTrue: [ '0' , (each padLeftTo: 20 with: $0) ]
				  ifFalse: [ '1' , each ] ]
]

{ #category : 'accessing' }
BrkVersionNumber >> suffix [

	^ suffix
]
