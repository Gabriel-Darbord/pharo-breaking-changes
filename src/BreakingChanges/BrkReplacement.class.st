"
I say what a user writes in place of something that is gone, and how the tool knows it.

When I have two patterns, Pharo can change the code of the user by itself. The patterns are the ones of `deprecated:transformWith:`.

	(BrkReplacement class: #Counter selector: #add: reason: 'the same code')
		renameFrom: #plus:;
		newPattern ""'`@receiver add: `@argument1'""
"
Class {
	#name : 'BrkReplacement',
	#superclass : 'Object',
	#instVars : [
		'reason',
		'className',
		'selector',
		'pattern',
		'newPattern'
	],
	#category : 'BreakingChanges-Comparison',
	#package : 'BreakingChanges',
	#tag : 'Comparison'
}

{ #category : 'instance creation' }
BrkReplacement class >> class: aClassName reason: aString [
	"Another class takes the place of the one that is gone."

	^ self new
		  className: aClassName;
		  reason: aString;
		  yourself
]

{ #category : 'instance creation' }
BrkReplacement class >> class: aClassName selector: aSelector reason: aString [

	^ (self class: aClassName reason: aString)
		  selector: aSelector;
		  yourself
]

{ #category : 'instance creation' }
BrkReplacement class >> text: aString [
	"What the author wrote. It names no method that a tool can use."

	^ self new
		  reason: aString;
		  yourself
]

{ #category : 'accessing' }
BrkReplacement >> advice [
	"What a user must know, without how the tool knows it."

	^ className ifNil: [ reason ] ifNotNil: [ 'Use {1}' format: { self text } ]
]

{ #category : 'converting' }
BrkReplacement >> asJSON [

	^ OrderedDictionary new
		  at: 'text' put: self text;
		  at: 'reason' put: reason;
		  at: 'pattern' put: pattern;
		  at: 'newPattern' put: newPattern;
		  yourself
]

{ #category : 'accessing' }
BrkReplacement >> className [

	^ className
]

{ #category : 'accessing' }
BrkReplacement >> className: aSymbol [

	className := aSymbol
]

{ #category : 'testing' }
BrkReplacement >> isAutomatic [
	"Pharo can do the change by itself."

	^ pattern isNotNil
]

{ #category : 'accessing' }
BrkReplacement >> isMessage [
	"My patterns can also be names of classes."

	^ pattern isNotNil and: [ pattern includes: $` ]
]

{ #category : 'accessing' }
BrkReplacement >> newPattern [

	^ newPattern
]

{ #category : 'accessing' }
BrkReplacement >> pattern [

	^ pattern
]

{ #category : 'accessing' }
BrkReplacement >> pattern: aString newPattern: anotherString [

	pattern := aString.
	newPattern := anotherString
]

{ #category : 'private' }
BrkReplacement >> patternOf: aSelector [

	aSelector isUnary ifTrue: [ ^ '`@receiver ' , aSelector ].
	aSelector isBinary ifTrue: [ ^ '`@receiver {1} `@argument1' format: { aSelector } ].
	^ String streamContents: [ :stream |
			  stream nextPutAll: '`@receiver'.
			  aSelector keywords withIndexDo: [ :keyword :index |
					  stream
						  space;
						  nextPutAll: keyword;
						  nextPutAll: ' `@argument';
						  print: index ] ]
]

{ #category : 'printing' }
BrkReplacement >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self text;
		nextPut: $)
]

{ #category : 'accessing' }
BrkReplacement >> reason [

	^ reason
]

{ #category : 'accessing' }
BrkReplacement >> reason: aString [

	reason := aString
]

{ #category : 'accessing' }
BrkReplacement >> renameClassFrom: aClassName [

	self pattern: aClassName asString newPattern: className asString
]

{ #category : 'accessing' }
BrkReplacement >> renameFrom: aSelector [
	"With another number of arguments, only the author knows what to give."

	aSelector numArgs = selector numArgs ifFalse: [ ^ self ].
	self pattern: (self patternOf: aSelector) newPattern: (self patternOf: selector)
]

{ #category : 'accessing' }
BrkReplacement >> selector [

	^ selector
]

{ #category : 'accessing' }
BrkReplacement >> selector: aSymbol [

	selector := aSymbol
]

{ #category : 'accessing' }
BrkReplacement >> sentence [

	^ className ifNil: [ 'The author says: ' , reason ] ifNotNil: [
			  'Use {1}: {2}' format: {
					  self text.
					  reason } ]
]

{ #category : 'accessing' }
BrkReplacement >> text [

	selector ifNotNil: [
			^ '`{1}>>#{2}`' format: {
					  className.
					  selector } ].
	className ifNotNil: [ ^ '`{1}`' format: { className } ].
	^ reason
]
