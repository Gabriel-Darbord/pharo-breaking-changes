"
I am an image file and the virtual machine that runs it. I run a script in a process of its own, so that the image of the user is never touched.

	(BrkImage vm: '/pharo-vm/pharo' file: 'Pharo.image' asFileReference)
		run: '3 + 4' named: 'sum' for: 10

The process gets an empty home folder: the code of a project must not see the settings of the user.
"
Class {
	#name : 'BrkImage',
	#superclass : 'Object',
	#instVars : [
		'vm',
		'file',
		'home'
	],
	#category : 'BreakingChanges-Images',
	#package : 'BreakingChanges',
	#tag : 'Images'
}

{ #category : 'instance creation' }
BrkImage class >> vm: aFileName file: aFileReference [

	^ self new setVm: aFileName asFileReference fullName file: aFileReference asFileReference
]

{ #category : 'running' }
BrkImage >> commandFor: aScript named: aName saving: aBoolean [
	"Pharo reads the script as pieces with an exclamation mark between them. One script is one file, so that a person can run it again."

	| script arguments |
	script := self folder / (aName , '.st').
	script ensureDelete.
	script writeStreamDo: [ :stream | stream nextPutAll: aScript withUnixLineEndings ].
	arguments := OrderedCollection new.
	arguments
		add: vm;
		add: '--headless';
		add: file fullName;
		add: '--no-default-preferences';
		add: 'st'.
	aBoolean ifTrue: [ arguments add: '--save' ].
	arguments
		add: '--quit';
		add: script fullName.
	^ (BrkCommand arguments: arguments in: self folder)
		  variable: 'HOME' value: home ensureCreateDirectory fullName;
		  yourself
]

{ #category : 'private' }
BrkImage >> copy: aFileReference to: anotherFileReference [

	| names run |
	names := ' ' join: ({
			          aFileReference.
			          anotherFileReference } collect: [ :each | BrkCommand quote: each fullName ]).
	run := (BrkCommand line: 'sh -c ' , (BrkCommand quote: ('cp -c {1} 2>/dev/null || cp {1}' format: { names })) in: self folder)
		       run.
	run succeeded ifFalse: [ BrkError signal: run message ]
]

{ #category : 'copying' }
BrkImage >> copyTo: aFileReference [
	"The sources are big and never change, so the copy shares them. On a Mac, `cp -c` shares the image too, until one of them changes."

	| copy changes |
	aFileReference ensureCreateDirectory.
	copy := aFileReference / 'project.image'.
	changes := file withExtension: 'changes'.
	self copy: file to: copy.
	changes exists ifTrue: [ self copy: changes to: (copy withExtension: 'changes') ].
	self folder files select: [ :each | each extension = 'sources' ] thenDo: [ :each | self link: each in: aFileReference ].
	^ self class vm: vm file: copy
]

{ #category : 'testing' }
BrkImage >> exists [

	^ file exists and: [ vm asFileReference exists ]
]

{ #category : 'accessing' }
BrkImage >> file [

	^ file
]

{ #category : 'accessing' }
BrkImage >> folder [

	^ file parent
]

{ #category : 'private' }
BrkImage >> link: aFileReference in: aFolder [

	(BrkCommand
		 arguments: {
				 'ln'.
				 '-sf'.
				 aFileReference fullName.
				 aFolder fullName }
		 in: aFolder) run
]

{ #category : 'accessing' }
BrkImage >> pharoVersion [
	"Such as '13', or nil when the image does not start."

	| run |
	run := self run: 'Stdio stdout nextPutAll: ''Pharo '', SystemVersion current major asString; lf' named: 'version' for: 60.
	^ run succeeded ifTrue: [ (run log lines last: 1) first allButFirst: 6 ]
]

{ #category : 'printing' }
BrkImage >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: file basename;
		nextPut: $)
]

{ #category : 'running' }
BrkImage >> run: aScript named: aName for: seconds [

	^ (self commandFor: aScript named: aName saving: false)
		  seconds: seconds;
		  run
]

{ #category : 'running' }
BrkImage >> runAndSave: aScript named: aName for: seconds [

	^ (self commandFor: aScript named: aName saving: true)
		  seconds: seconds;
		  run
]

{ #category : 'initialization' }
BrkImage >> setVm: aFileName file: aFileReference [

	vm := aFileName.
	file := aFileReference.
	home := aFileReference parent / 'home'
]

{ #category : 'accessing' }
BrkImage >> vm [

	^ vm
]
