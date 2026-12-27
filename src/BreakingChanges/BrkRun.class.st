"
I am the end of a command: its exit status and what it printed.

	(BrkRun status: 1 log: 'Instance of Counter did not understand #add:') message
"
Class {
	#name : 'BrkRun',
	#superclass : 'Object',
	#instVars : [
		'status',
		'log'
	],
	#category : 'BreakingChanges-Images',
	#package : 'BreakingChanges',
	#tag : 'Images'
}

{ #category : 'instance creation' }
BrkRun class >> status: anInteger log: aString [

	^ self new setStatus: anInteger log: aString
]

{ #category : 'private' }
BrkRun >> compilerMessageIn: aText [
	"`OCCodeError:... UndefinedObject>>#DoIt 16:Undeclared variable->Counter`, followed by the stack."

	| text |
	(aText beginsWith: 'OCCodeError') ifFalse: [ ^ aText ].
	text := aText lines first.
	text := text allButFirst: (text indexOfSubCollection: '#DoIt') + 5.
	^ (text copyAfter: $:) copyReplaceAll: '->' with: ': '
]

{ #category : 'testing' }
BrkRun >> failed [

	^ self succeeded not
]

{ #category : 'private' }
BrkRun >> lastIndexOf: aText [

	| index next |
	index := 0.
	[ (next := log findString: aText startingAt: index + 1) > 0 ] whileTrue: [ index := next ].
	^ index
]

{ #category : 'accessing' }
BrkRun >> log [

	^ log
]

{ #category : 'accessing' }
BrkRun >> message [
	"The error alone. Pharo prints each error in red, and stops at the last one."

	| red start end |
	self ranTooLong ifTrue: [ ^ 'It did not end in time' ].
	red := (String with: Character escape) , '[31m'.
	start := self lastIndexOf: red.
	start = 0 ifTrue: [ ^ self shortened: (log lines ifEmpty: [ '' ] ifNotEmpty: [ :lines | lines last ]) ].
	start := start + red size.
	end := log indexOf: Character escape startingAt: start ifAbsent: [ log size + 1 ].
	^ self shortened: (self compilerMessageIn: (log copyFrom: start to: end - 1))
]

{ #category : 'printing' }
BrkRun >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: status;
		nextPutAll: ' ';
		nextPutAll: self message;
		nextPut: $)
]

{ #category : 'testing' }
BrkRun >> ranTooLong [

	^ status = 137
]

{ #category : 'initialization' }
BrkRun >> setStatus: anInteger log: aString [

	status := anInteger.
	log := aString
]

{ #category : 'private' }
BrkRun >> shortened: aText [

	^ (' ' join: (aText lines collect: [ :each | each trimBoth ])) trimBoth truncateTo: 300
]

{ #category : 'accessing' }
BrkRun >> stack [
	"The calls that led to the last error, the innermost first. Pharo writes each one as `Counter(Bag)>>add:`, sometimes with the code of a block before it."

	| start |
	start := self lastIndexOf: (String with: Character escape) , '[31m'.
	start = 0 ifTrue: [ ^ #(  ) ].
	start := log indexOf: Character escape startingAt: start + 1 ifAbsent: [ ^ #(  ) ].
	^ ('[A-Z]\w*( class)?(\([A-Z]\w*( class)?\))?>>(\w[\w:]*|[^\w\s]+)' asRegex matchesIn: (log allButFirst: start))
		  collect: [ :each | BrkCall from: each ]
		  as: Array
]

{ #category : 'accessing' }
BrkRun >> status [

	^ status
]

{ #category : 'testing' }
BrkRun >> succeeded [

	^ status = 0
]
