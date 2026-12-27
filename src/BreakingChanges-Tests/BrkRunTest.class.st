"
I test commands of the shell and how their result is read. No Pharo image starts.
"
Class {
	#name : 'BrkRunTest',
	#superclass : 'TestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'private' }
BrkRunTest >> red: aString [

	^ '{1}[31m{2}
{1}[0m' format: {
			  Character escape asString.
			  aString }
]

{ #category : 'tests' }
BrkRunTest >> testCleanClones [
	"One clone is clean, one has a changed file, and one has the lock of a command that was stopped."

	| folder workspace |
	folder := FileReference newTempFilePrefix: 'clones' suffix: ''.
	folder ensureCreateDirectory.
	[
		(BrkCommand
			 line:
			 'for each in clean changed locked; do git init --quiet owner/$each; done; touch owner/changed/file owner/locked/.git/index.lock'
			 in: folder) run.
		workspace := (BrkWorkspace folder: folder / 'work' stockImage: nil)
			             clones: folder;
			             yourself.
		workspace cleanClones.
		self assert: ((folder / 'owner') directories collect: [ :each | each basename ] as: Array) equals: #( 'clean' ) ] ensure: [
		folder ensureDeleteAll ]
]

{ #category : 'tests' }
BrkRunTest >> testCommand [

	| run |
	run := (BrkCommand arguments: #( 'echo' 'it''s $HOME' ) in: FileLocator temp asFileReference) run.
	self assert: run succeeded.
	self assert: run log trimBoth equals: 'it''s $HOME'
]

{ #category : 'tests' }
BrkRunTest >> testCommandGetsItsVariables [

	| run |
	run := (BrkCommand line: 'sh -c ''echo $COUNTER''' in: FileLocator temp asFileReference)
		       variable: 'COUNTER' value: 'a b';
		       run.
	self assert: run log trimBoth equals: 'a b'
]

{ #category : 'tests' }
BrkRunTest >> testCommandIsStoppedAtItsLimit [

	| run |
	run := (BrkCommand arguments: #( 'sleep' '30' ) in: FileLocator temp asFileReference)
		       seconds: 1;
		       run.
	self assert: run failed.
	self assert: run ranTooLong
]

{ #category : 'tests' }
BrkRunTest >> testCommandThatFails [

	self assert: (BrkCommand line: 'sh -c ''exit 3''' in: FileLocator temp asFileReference) run status equals: 3
]

{ #category : 'tests' }
BrkRunTest >> testMessageIsTheLastError [

	| log |
	log := (self red: 'SocketError: Address already in use') , 'Counter>>start
' , (self red: 'Instance of Counter did not understand #add:') , 'Counter(Object)>>doesNotUnderstand: #add:'.
	self assert: (BrkRun status: 1 log: log) message equals: 'Instance of Counter did not understand #add:'
]

{ #category : 'tests' }
BrkRunTest >> testMessageOfTheCompiler [

	self
		assert:
			(BrkRun
				 status: 1
				 log: (self red: 'OCCodeError:OCUndeclaredVariableNotice UndefinedObject>>#DoIt 1:Undeclared variable->Counter')) message
		equals: 'Undeclared variable: Counter'
]

{ #category : 'tests' }
BrkRunTest >> testStack [
	"Pharo 13 writes the code of a block, and later versions do not."

	| log stack |
	log := (self red: 'SocketError: Address already in use') , 'Clock>>start
' , (self red: 'Error in Clock>>stop') , 'Counter(Bag)>>add:
[ :x | aBlock value: x ] in Counter>>do: in Block: [ :x | aBlock value: x ]
[ ] in Counter class(Bag class)>>new
Counter class(Object)>>->'.
	stack := (BrkRun status: 1 log: log) stack.
	self assert: (stack collect: [ :each | each selector ]) equals: #( 'add:' 'do:' 'new' '->' ).
	self assert: (stack collect: [ :each | each writer ]) equals: #( 'Bag' 'Counter' 'Bag' 'Object' ).
	self assert: (stack collect: [ :each | each receiver ]) equals: #( 'Counter' 'Counter' 'Counter' 'Counter class' ).
	self assert: (stack collect: [ :each | each isClassSide ]) equals: #( false false true false ).
	self assertEmpty: (BrkRun status: 0 log: 'Counter>>add:') stack
]
