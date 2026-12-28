"
I am a text that the tool writes, in Markdown or in another format. I have the parts that every such text needs.

A subclass says what it writes in `writeContents`, and the name of its file in `fileName`.

	(BrkReport for: check) contents
"
Class {
	#name : 'BrkPage',
	#superclass : 'Object',
	#instVars : [
		'stream'
	],
	#category : 'BreakingChanges-Answer',
	#package : 'BreakingChanges',
	#tag : 'Answer'
}

{ #category : 'writing - parts' }
BrkPage >> code: aString indent: anInteger [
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
BrkPage >> contents [

	^ String streamContents: [ :aStream |
			  stream := aStream.
			  self writeContents ]
]

{ #category : 'accessing' }
BrkPage >> fileName [

	^ self subclassResponsibility
]

{ #category : 'writing - parts' }
BrkPage >> items: aCollection do: aBlock ifMore: anotherBlock [
	"A long list hides what matters, so I write its beginning, and then how many are left."

	(aCollection asArray first: (aCollection size min: self limit)) do: aBlock.
	aCollection size > self limit ifTrue: [ anotherBlock value: aCollection size - self limit ]
]

{ #category : 'accessing' }
BrkPage >> limit [

	^ 50
]

{ #category : 'writing - parts' }
BrkPage >> line: aString [

	stream
		nextPutAll: aString;
		lf
]

{ #category : 'writing - parts' }
BrkPage >> title: aString level: anInteger [
	"With one empty line before me and after me."

	(stream position = 0 or: [ stream contents endsWith: String lf , String lf ]) ifFalse: [ stream lf ].
	stream next: anInteger put: $#.
	self line: ' ' , aString.
	stream lf
]

{ #category : 'writing' }
BrkPage >> writeContents [

	self subclassResponsibility
]

{ #category : 'writing' }
BrkPage >> writeIn: aFileReference [

	| file |
	file := aFileReference ensureCreateDirectory / self fileName.
	file ensureDelete.
	file writeStreamDo: [ :aStream | aStream nextPutAll: self contents withUnixLineEndings ].
	^ file
]
