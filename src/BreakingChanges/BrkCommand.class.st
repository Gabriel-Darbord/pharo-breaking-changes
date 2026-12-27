"
I am a command of the shell with a time limit. I run beside the image, which can do other work, or start another command, until I end.

	(BrkCommand arguments: #( 'git' '--version' ) in: FileLocator temp asFileReference) run log

A command that is stopped at its limit has the status 137, as in the shell.
"
Class {
	#name : 'BrkCommand',
	#superclass : 'Object',
	#instVars : [
		'line',
		'folder',
		'seconds',
		'logFile',
		'variables'
	],
	#category : 'BreakingChanges-Images',
	#package : 'BreakingChanges',
	#tag : 'Images'
}

{ #category : 'instance creation' }
BrkCommand class >> arguments: aCollection in: aFileReference [

	^ self line: (' ' join: (aCollection collect: [ :each | self quote: each ])) in: aFileReference
]

{ #category : 'instance creation' }
BrkCommand class >> line: aString in: aFileReference [

	^ self new setLine: aString folder: aFileReference
]

{ #category : 'accessing' }
BrkCommand class >> quote: aString [

	^ '''' , (aString asString copyReplaceAll: '''' with: '''\''''') , ''''
]

{ #category : 'private' }
BrkCommand >> assignments [

	^ String streamContents: [ :stream |
			  variables keysAndValuesDo: [ :name :value |
					  stream
						  nextPutAll: name;
						  nextPut: $=;
						  nextPutAll: (self class quote: value);
						  space ] ]
]

{ #category : 'private' }
BrkCommand >> contentsOfLog [
	"A program can print anything."

	^ logFile exists
		  ifTrue: [ logFile binaryReadStreamDo: [ :stream | ZnUTF8Encoder new beLenient decodeBytes: stream upToEnd ] ]
		  ifFalse: [ '' ]
]

{ #category : 'initialization' }
BrkCommand >> initialize [

	super initialize.
	seconds := 60.
	variables := OrderedDictionary new
]

{ #category : 'running' }
BrkCommand >> run [

	^ self
		  start;
		  wait
]

{ #category : 'private' }
BrkCommand >> script [
	"The status is written beside and then moved, so that nobody reads half of it."

	^ '(
cd {1} || exit
{2} {3} > {4} 2>&1 & command=$!
tries=0
while kill -0 $command 2>/dev/null; do
[ $tries -ge {5} ] && kill -9 $command
tries=$((tries + 1)); sleep 0.05
done
wait $command; echo $? > {6}.part; mv {6}.part {6}
) > /dev/null 2>&1 &' format: {
			  (self class quote: folder fullName).
			  self assignments.
			  line.
			  (self class quote: logFile fullName).
			  (seconds * 20).
			  (self class quote: self statusFile fullName) }
]

{ #category : 'accessing' }
BrkCommand >> seconds: anInteger [

	seconds := anInteger
]

{ #category : 'initialization' }
BrkCommand >> setLine: aString folder: aFileReference [
	"The folder can be one of the user, so I write nothing there."

	line := aString.
	folder := aFileReference.
	logFile := FileLocator temp asFileReference / ('breaking-changes-' , UUID new asString36)
]

{ #category : 'running' }
BrkCommand >> start [
	"The source of a method has the line ends of old Macs, which a shell does not know."

	LibC system: self script withUnixLineEndings
]

{ #category : 'private' }
BrkCommand >> statusFile [

	^ logFile withExtension: 'status'
]

{ #category : 'accessing' }
BrkCommand >> variable: aName value: aString [

	variables at: aName put: aString
]

{ #category : 'running' }
BrkCommand >> wait [
	"The shell stops the command at its limit. The image stops waiting a little later, in case the shell itself is gone."

	| status log deadline |
	deadline := DateAndTime now + (seconds + 30) seconds.
	[ self statusFile exists ] whileFalse: [
			DateAndTime now > deadline ifTrue: [ ^ BrkRun status: 137 log: self contentsOfLog ].
			10 milliSeconds wait ].
	status := self statusFile contents trimBoth asInteger.
	log := self contentsOfLog.
	self statusFile delete.
	logFile ensureDelete.
	^ BrkRun status: status log: log
]
