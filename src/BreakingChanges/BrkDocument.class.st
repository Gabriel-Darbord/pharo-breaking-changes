"
I am a file that the tool writes about a check that ran. Each subclass writes one, for one kind of reader.

	(BrkReport for: check) contents.
	(BrkReport for: check) writeIn: 'breaking-changes-report' asFileReference
"
Class {
	#name : 'BrkDocument',
	#superclass : 'Object',
	#instVars : [
		'check',
		'stream'
	],
	#category : 'BreakingChanges-Answer',
	#package : 'BreakingChanges',
	#tag : 'Answer'
}

{ #category : 'instance creation' }
BrkDocument class >> for: aCheck [

	^ self new setCheck: aCheck
]

{ #category : 'instance creation' }
BrkDocument class >> writeAllFor: aCheck in: aFileReference [

	^ self subclasses collect: [ :each | (each for: aCheck) writeIn: aFileReference ]
]

{ #category : 'writing - parts' }
BrkDocument >> code: aString indent: anInteger [
	"A block of Pharo code in Markdown, possibly inside a list."

	| margin |
	margin := String new: anInteger withAll: Character space.
	self line: margin , '```smalltalk'.
	aString lines do: [ :each |
			self line: (each isEmpty
					 ifTrue: [ '' ]
					 ifFalse: [ margin , each ]) ].
	self line: margin , '```'
]

{ #category : 'accessing' }
BrkDocument >> contents [

	^ String streamContents: [ :aStream |
			  stream := aStream.
			  self writeContents ]
]

{ #category : 'accessing' }
BrkDocument >> fileName [

	^ self subclassResponsibility
]

{ #category : 'writing - parts' }
BrkDocument >> items: aCollection do: aBlock ifMore: anotherBlock [
	"A long list hides what matters, so I write its beginning, and then how many are left."

	(aCollection asArray first: (aCollection size min: self limit)) do: aBlock.
	aCollection size > self limit ifTrue: [ anotherBlock value: aCollection size - self limit ]
]

{ #category : 'accessing' }
BrkDocument >> limit [

	^ 50
]

{ #category : 'writing - parts' }
BrkDocument >> line: aString [

	stream
		nextPutAll: aString;
		lf
]

{ #category : 'initialization' }
BrkDocument >> setCheck: aCheck [

	check := aCheck
]

{ #category : 'writing - parts' }
BrkDocument >> title: aString level: anInteger [
	"With one empty line before me and after me."

	(stream position = 0 or: [ stream contents endsWith: String lf , String lf ]) ifFalse: [ stream lf ].
	stream next: anInteger put: $#.
	self line: ' ' , aString.
	stream lf
]

{ #category : 'writing' }
BrkDocument >> writeContents [

	self subclassResponsibility
]

{ #category : 'writing' }
BrkDocument >> writeIn: aFileReference [

	| file |
	file := aFileReference ensureCreateDirectory / self fileName.
	file ensureDelete.
	file writeStreamDo: [ :aStream | aStream nextPutAll: self contents withUnixLineEndings ].
	^ file
]
