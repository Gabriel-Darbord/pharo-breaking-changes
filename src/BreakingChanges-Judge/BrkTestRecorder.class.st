"
I run old tests inside an image that holds a project, and write down how each one ended. I work for `BrkJudge`, which checks the answers of the tool. So I share no code with the tool, and I need nothing but Pharo.

The job is a JSON file. Its key `tests` holds names of test classes, `packages` the old test packages that the image may still need, `skip` the tests that I must not run, and `only` the ones to run when it is not empty.

	BrkTestRecorder run: 'job.json'

I write one JSON object on each line, so that nothing is lost when a test ends the image.
"
Class {
	#name : 'BrkTestRecorder',
	#superclass : 'Object',
	#instVars : [
		'job',
		'output'
	],
	#category : 'BreakingChanges-Judge',
	#package : 'BreakingChanges-Judge'
}

{ #category : 'running' }
BrkTestRecorder class >> run: aFileName [

	| job |
	job := aFileName asFileReference readStreamDo: [ :stream | STONJSON fromStream: stream ].
	^ self new record: job
]

{ #category : 'private' }
BrkTestRecorder >> ancestorsOf: aBehavior [

	| names |
	names := OrderedCollection new.
	aBehavior withAllSuperclassesDo: [ :each |
			names add: each instanceSide name asString.
			each instanceSide traits do: [ :trait | names add: trait name asString ] ].
	^ names asArray
]

{ #category : 'recording' }
BrkTestRecorder >> answer: aQuestion [
	"Whether a class is here, understands a message, and where the method comes from."

	| class method |
	class := self behaviorNamed: (aQuestion at: 'class').
	method := class ifNotNil: [ (aQuestion at: 'selector') ifNotNil: [ :selector | class lookupSelector: selector asSymbol ] ].
	self write: {
			('class' -> (aQuestion at: 'class')).
			('selector' -> (aQuestion at: 'selector')).
			('exists' -> class isNotNil).
			('classPackage' -> (class ifNotNil: [ class instanceSide package name asString ])).
			('ancestors' -> (class ifNil: [ #(  ) ] ifNotNil: [ self ancestorsOf: class ])).
			('understands' -> method isNotNil).
			('package' -> (method ifNotNil: [ method package name asString ])) }
]

{ #category : 'private' }
BrkTestRecorder >> behaviorNamed: aName [

	| class |
	class := self class environment at: (aName copyReplaceAll: ' class' with: '') asSymbol ifAbsent: [ ^ nil ].
	class isBehavior ifFalse: [ ^ nil ].
	^ (aName endsWith: ' class')
		  ifTrue: [ class class ]
		  ifFalse: [ class ]
]

{ #category : 'recording' }
BrkTestRecorder >> loadMissingPackages [
	"The baseline of the new version may no longer name an old test package."

	| present |
	present := self class environment packageOrganizer packageNames collect: [ :each | each asString ].
	(job at: 'packages') do: [ :each |
			(present includes: each) ifFalse: [
					[
						((TonelRepository new
							  directory: (job at: 'folder') asFileReference;
							  yourself) versionFromFileNamed: each) load ]
						on: Error
						do: [ :error |
								self write: {
										('notLoaded' -> each).
										('message' -> error description asString) } ] ] ]
]

{ #category : 'private' }
BrkTestRecorder >> messageOf: anError [

	^ [ (anError messageText ifNil: [ '' ]) asString truncateTo: 300 ]
		  on: Error
		  do: [ :error | error return: '' ]
]

{ #category : 'recording' }
BrkTestRecorder >> record: aDictionary [

	job := aDictionary.
	(job at: 'output') asFileReference writeStreamDo: [ :stream |
			output := stream.
			self loadMissingPackages.
			(job at: 'tests') do: [ :each | self recordTestsOf: each ].
			(job at: 'questions') do: [ :each | self answer: each ].
			self write: { ('end' -> true) } ]
]

{ #category : 'recording' }
BrkTestRecorder >> recordTest: aSelector of: aClass [

	| name test |
	name := aClass name , '>>#' , aSelector.
	((job at: 'skip') includes: name) ifTrue: [ ^ self ].
	((job at: 'only') isEmpty or: [ (job at: 'only') includes: name ]) ifFalse: [ ^ self ].
	self write: { ('started' -> name) }.
	test := aClass selector: aSelector.
	[
		test runCaseManaged.
		self write: {
				('test' -> name).
				('passed' -> true) } ]
		on: Error , TestFailure , TestSkipped , Halt
		do: [ :error |
				self writeFailure: error of: name.
				error return ]
]

{ #category : 'recording' }
BrkTestRecorder >> recordTestsOf: aClassName [

	| class |
	class := self behaviorNamed: aClassName.
	(class isNil or: [ (class inheritsFrom: TestCase) not ]) ifTrue: [
			^ self write: {
					  ('missing' -> aClassName).
					  ('undeclared' -> (class ifNil: [ #(  ) ] ifNotNil: [ { class superclass name asString } ])) } ].
	class isAbstract ifTrue: [ ^ self ].
	class allTestSelectors asArray sorted do: [ :each | self recordTest: each of: class ].
	[ class resources do: [ :each | each reset ] ]
		on: Error
		do: [ :error | error return ]
]

{ #category : 'private' }
BrkTestRecorder >> undeclaredNamesIn: aCompiledMethod [
	"A name that Pharo did not know when it compiled the method."

	^ aCompiledMethod literals
		  select: [ :each | each class name beginsWith: 'UndeclaredVariable' ]
		  thenCollect: [ :each | each name asString ]
]

{ #category : 'private' }
BrkTestRecorder >> write: associations [

	output
		nextPutAll: (STONJSON toString: associations asOrderedDictionary);
		lf;
		flush
]

{ #category : 'recording' }
BrkTestRecorder >> writeFailure: anError of: aName [

	| facts context stack undeclared |
	facts := OrderedCollection new.
	stack := OrderedCollection new.
	undeclared := Set new.
	context := anError signalerContext.
	[ context isNil or: [ stack size = 30 ] ] whileFalse: [
			stack add: context method method printString.
			stack size <= 6 ifTrue: [ undeclared addAll: (self undeclaredNamesIn: context method method) ].
			context := context sender ].
	facts
		add: 'test' -> aName;
		add: 'passed' -> false;
		add: 'exception' -> anError class name asString;
		add: 'message' -> (self messageOf: anError);
		add: 'undeclared' -> undeclared asArray;
		add: 'stack' -> stack asArray.
	(anError isKindOf: MessageNotUnderstood) ifTrue: [
			facts
				add: 'receiver' -> anError receiver class name asString;
				add: 'selector' -> anError message selector asString ].
	self write: facts
]
