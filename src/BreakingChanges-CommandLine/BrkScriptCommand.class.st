"
I am a command of the script `bin/breaking-changes`. The script starts an image so:

	pharo --headless tool.image --no-default-preferences perform BrkCommandLine run: /tmp/arguments

The file holds one argument on each line. Every version of Pharo knows this `perform`, and nothing has to be registered in the image.

I read the arguments, and I say what goes wrong. A subclass has its own `optionNames`, does its work in `run`, and answers the exit status there.
"
Class {
	#name : 'BrkScriptCommand',
	#superclass : 'Object',
	#instVars : [
		'options',
		'arguments',
		'output'
	],
	#category : 'BreakingChanges-CommandLine',
	#package : 'BreakingChanges-CommandLine'
}

{ #category : 'running' }
BrkScriptCommand class >> run: aFileName [
	"Run the command that the file holds, and leave the image."

	| status |
	status := [ (self with: (aFileName asFileReference contents lines reject: [ :each | each isEmpty ])) run ]
		          on: Error
		          do: [ :error | self new fail: error ].
	(Exit status: status) signal
]

{ #category : 'instance creation' }
BrkScriptCommand class >> with: someArguments [

	^ self new readArguments: someArguments
]

{ #category : 'accessing' }
BrkScriptCommand >> baseFolder [
	"Where the caller stands. Names of folders begin there."

	^ (self option: 'from' ifNone: [ FileSystem workingDirectory fullName ]) asFileReference
]

{ #category : 'running' }
BrkScriptCommand >> fail: anError [
	"An error of the caller needs no stack. Any other error is one of the tool."

	self say: 'breaking-changes: ' , anError messageText asString.
	(anError isKindOf: BrkError) ifFalse: [ self say: anError signalerContext shortStack ].
	^ 2
]

{ #category : 'initialization' }
BrkScriptCommand >> initialize [

	super initialize.
	options := Dictionary new.
	arguments := #(  ).
	output := Stdio stdout
]

{ #category : 'accessing' }
BrkScriptCommand >> local [
	"The folder where the script installs the images."

	^ (self option: 'local' ifNone: [ BrkError signal: 'The option --local is missing' ]) asFileReference
]

{ #category : 'accessing' }
BrkScriptCommand >> option: aName ifNone: aBlock [

	^ options at: aName ifAbsent: aBlock
]

{ #category : 'accessing' }
BrkScriptCommand >> optionNames [
	"All that can follow `--`. The script gives `from`, `local` and `work` by itself."

	^ self subclassResponsibility
]

{ #category : 'initialization' }
BrkScriptCommand >> output: aStream [

	output := aStream
]

{ #category : 'accessing' }
BrkScriptCommand >> pharoVersions [
	"All that are installed, or those that the caller chose."

	| installed chosen |
	installed := ((self local / 'pharo') directories collect: [ :each | each basename ]) sorted.
	chosen := options at: 'pharo' ifPresent: [ :text | ',' split: text ] ifAbsent: [ installed ].
	chosen do: [ :each |
			(installed includes: each) ifFalse: [
				BrkError signal: ('Pharo {1} is not installed. Run: breaking-changes install {1}' format: { each }) ] ].
	chosen ifEmpty: [ BrkError signal: 'No Pharo is installed. Run: breaking-changes install' ].
	^ chosen
]

{ #category : 'private' }
BrkScriptCommand >> readArgument: aString from: aStream [

	| name |
	(aString beginsWith: '--') ifFalse: [ ^ arguments add: aString ].
	name := aString allButFirst: 2.
	(self optionNames includes: name) ifFalse: [ BrkError signal: 'There is no option --' , name ].
	aStream atEnd ifTrue: [ BrkError signal: ('The option --{1} needs a value' format: { name }) ].
	options at: name put: aStream next
]

{ #category : 'initialization' }
BrkScriptCommand >> readArguments: someArguments [

	| stream |
	arguments := OrderedCollection new.
	stream := someArguments readStream.
	[ stream atEnd ] whileFalse: [ self readArgument: stream next from: stream ].
	arguments size > 2 ifTrue: [ BrkError signal: self tooMany , ': ' , (' ' join: arguments) ]
]

{ #category : 'running' }
BrkScriptCommand >> run [
	"Do the work, and answer the exit status."

	^ self subclassResponsibility
]

{ #category : 'private' }
BrkScriptCommand >> say: aString [
	"The standard output takes bytes."

	output
		nextPutAll: (aString withUnixLineEndings , String lf) utf8Encoded;
		flush
]

{ #category : 'private' }
BrkScriptCommand >> tooMany [
	"What to say to who writes more than two arguments."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
BrkScriptCommand >> work [

	^ (self option: 'work' ifNone: [ (FileLocator temp / 'breaking-changes') fullName ]) asFileReference
]
