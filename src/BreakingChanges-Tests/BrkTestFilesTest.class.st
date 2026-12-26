"
I test how the judge finds the test classes of a project. It reads the files as text, and does not trust the reader of the tool.
"
Class {
	#name : 'BrkTestFilesTest',
	#superclass : 'TestCase',
	#instVars : [
		'folder'
	],
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'running' }
BrkTestFilesTest >> setUp [

	super setUp.
	folder := FileSystem memory root.
	self write: 'Counter' superclass: '''Object''' in: 'Counter'.
	self write: 'CounterCheck' superclass: '#BaseCheck' in: 'Counter'.
	self write: 'BaseCheck' superclass: '''TestCase''' in: 'Checks'.
	self write: 'Helper' superclass: '''Object''' in: 'Counter-Tests'
]

{ #category : 'tests' }
BrkTestFilesTest >> testSuperclassOfAnotherProject [

	self write: 'WebCheck' superclass: '''WebTestCase''' in: 'Counter'.
	self assert: ((BrkTestFiles in: folder) isTestClass: 'WebCheck').
	self deny: ((BrkTestFiles in: folder) isTestClass: 'Counter')
]

{ #category : 'tests' }
BrkTestFilesTest >> testTestClasses [

	self assert: (BrkTestFiles in: folder) testClasses asArray equals: #( 'BaseCheck' 'CounterCheck' )
]

{ #category : 'tests' }
BrkTestFilesTest >> testTestPackages [

	self
		assertCollection: ((BrkTestFiles in: folder) testPackages collect: [ :each | each basename ])
		hasSameElements: #( 'Checks' 'Counter-Tests' )
]

{ #category : 'tests' }
BrkTestFilesTest >> testTestsBetweenOtherClasses [

	self
		assert: ((BrkTestFiles in: folder) testFilesElsewhere collect: [ :each | each basename ] as: Array)
		equals: #( 'CounterCheck.class.st' )
]

{ #category : 'private' }
BrkTestFilesTest >> write: aClassName superclass: aLiteral in: aPackageName [

	(folder / aPackageName) ensureCreateDirectory / (aClassName , '.class.st') writeStreamDo: [ :stream |
			stream nextPutAll: (String streamContents: [ :text |
						 text
							 nextPutAll: 'Class {';
							 lf;
							 nextPutAll: '	#name : ''' , aClassName , ''',';
							 lf;
							 nextPutAll: '	#superclass : ' , aLiteral , ',';
							 lf;
							 nextPutAll: '	#package : ''' , aPackageName , '''';
							 lf;
							 nextPutAll: '}';
							 lf ]) ]
]
