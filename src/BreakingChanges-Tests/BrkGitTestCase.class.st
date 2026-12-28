"
I give a temporary folder with a Git repository to the tests that need one. I need no network.
"
Class {
	#name : 'BrkGitTestCase',
	#superclass : 'TestCase',
	#instVars : [
		'folder'
	],
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'testing' }
BrkGitTestCase class >> isAbstract [

	^ self == BrkGitTestCase
]

{ #category : 'private' }
BrkGitTestCase >> commit: aString to: aFileName tag: aTag [

	self write: aString to: aFileName.
	self git: #( 'add' '--all' ).
	self git: {
			'commit'.
			'--quiet'.
			'-m'.
			aTag }.
	self git: {
			'tag'.
			aTag }
]

{ #category : 'private' }
BrkGitTestCase >> git: arguments [

	| run |
	run := (BrkCommand
		        arguments:
			        #( 'git' '-c' 'user.name=test' '-c' 'user.email=test@example.org' '-c' 'commit.gpgsign=false' '-c' 'tag.gpgsign=false' )
			        , arguments
		        in: folder) run.
	self assert: run succeeded description: [ run log ]
]

{ #category : 'running' }
BrkGitTestCase >> setUp [

	super setUp.
	folder := (FileLocator temp asFileReference / ('breaking-changes-test-' , UUID new asString36)) ensureCreateDirectory.
	self git: #( 'init' '--quiet' '--initial-branch=main' )
]

{ #category : 'running' }
BrkGitTestCase >> tearDown [

	folder ensureDeleteAll.
	super tearDown
]

{ #category : 'private' }
BrkGitTestCase >> write: aString to: aFileName [

	(folder / aFileName)
		ensureDelete;
		writeStreamDo: [ :stream | stream nextPutAll: aString ]
]
