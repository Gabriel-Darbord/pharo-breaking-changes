"
I say which version number is honest for a check that ran.

- A certain break of something public asks for a major version.
- New public classes and methods, and new deprecations, ask for a minor one.
- All the rest is a patch.

Possible breaks and changes of behaviour do not decide: a person must read them. When a version does not load, I know nothing, and my level is nil.

	(BrkAdvice for: check) level ""#major""
"
Class {
	#name : 'BrkAdvice',
	#superclass : 'Object',
	#instVars : [
		'check'
	],
	#category : 'BreakingChanges-Answer',
	#package : 'BreakingChanges',
	#tag : 'Answer'
}

{ #category : 'instance creation' }
BrkAdvice class >> for: aCheck [

	^ self new setCheck: aCheck
]

{ #category : 'advice' }
BrkAdvice >> allows: aLevel [
	"Whether a version of this level promises no more than what is true. Without advice, nothing is allowed."

	| levels |
	levels := BrkVersionNumber levels.
	^ self level isNotNil and: [ (levels indexOf: aLevel) >= (levels indexOf: self level) ]
]

{ #category : 'advice' }
BrkAdvice >> level [
	"Of the change, as Semantic Versioning names it, or nil."

	check certainBreaks ifNotEmpty: [ ^ #major ].
	check isComplete ifFalse: [ ^ nil ].
	^ (check additions isEmpty and: [ check deprecations isEmpty ])
		  ifTrue: [ #patch ]
		  ifFalse: [ #minor ]
]

{ #category : 'advice' }
BrkAdvice >> nextVersion [
	"The smallest honest number, or nil when the old version has no number."

	| number |
	self level ifNil: [ ^ nil ].
	number := BrkVersionNumber from: check oldLabel.
	^ number ifNotNil: [ (number next: self level) asString ]
]

{ #category : 'advice' }
BrkAdvice >> reason [

	self level ifNil: [ ^ 'the comparison is not complete' ].
	check certainBreaks ifNotEmpty: [ :breaks |
			^ breaks size = 1
				  ifTrue: [ 'one break of something public is certain' ]
				  ifFalse: [ '{1} breaks of something public are certain' format: { breaks size } ] ].
	check additions ifNotEmpty: [ ^ 'nothing public is certainly broken, and there is something new' ].
	check deprecations ifNotEmpty: [ ^ 'nothing public is certainly broken, and something is newly deprecated' ].
	^ 'nothing public is certainly broken, and nothing is new'
]

{ #category : 'initialization' }
BrkAdvice >> setCheck: aCheck [

	check := aCheck
]
