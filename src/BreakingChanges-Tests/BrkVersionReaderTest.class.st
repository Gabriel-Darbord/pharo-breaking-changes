"
I test how a version is read from the Tonel files of a folder.
"
Class {
	#name : 'BrkVersionReaderTest',
	#superclass : 'TestCase',
	#instVars : [
		'folder'
	],
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'running' }
BrkVersionReaderTest >> setUp [

	super setUp.
	folder := FileLocator temp asFileReference / ('breaking-changes-test-' , UUID new asString36).
	self
		write:
			'Class { #name : ''Counter'', #superclass : ''Object'', #instVars : [ ''count'' ], #category : ''Counter'', #package : ''Counter'' }

{ #category : ''accessing'' }
Counter >> count [

	^ count
]
'
		to: 'code/Counter/Counter.class.st'.
	self write: 'Package { #name : ''Counter'' }' to: 'code/Counter/package.st'.
	self
		write: 'Extension { #name : ''Integer'' }

{ #category : ''*Counter-More'' }
Integer >> asCounter [

	^ Counter new
]
'
		to: 'code/Counter-More/Integer.extension.st'.
	self write: 'Package { #name : ''Counter-More'' }' to: 'code/Counter-More/package.st'
]

{ #category : 'running' }
BrkVersionReaderTest >> tearDown [

	folder ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
BrkVersionReaderTest >> testFindsTheSourcesWithoutProjectFile [

	self assert: (BrkVersionReader readFolder: folder) sourceFolder basename equals: 'code'
]

{ #category : 'tests' }
BrkVersionReaderTest >> testFollowsTheProjectFile [

	self write: '{ ''srcDirectory'' : ''code'' }' to: '.project'.
	self write: 'Package { #name : ''Old'' }' to: 'aaa/Old/package.st'.
	self assertCollection: (BrkVersionReader readFolder: folder) packageNames hasSameElements: #( 'Counter' 'Counter-More' )
]

{ #category : 'tests' }
BrkVersionReaderTest >> testReadsAPackageOnceMoreAfterAnError [

	| reader version |
	reader := BrkUnsteadyReader new
		          failures: 1;
		          yourself.
	version := reader readFolder: folder.
	self assertEmpty: reader problems.
	self assert: (version classNamed: #Counter) slots asArray equals: #( count )
]

{ #category : 'tests' }
BrkVersionReaderTest >> testReadsClassesAndExtensions [

	| version |
	version := BrkVersionReader readFolder: folder.
	self assert: (version classNamed: #Counter) slots asArray equals: #( count ).
	self assert: ((version classNamed: #Counter) localMethod: #count classSide: false) protocol equals: 'accessing'.
	self assert: ((version classNamed: #Integer) localMethod: #asCounter classSide: false) packageName equals: 'Counter-More'
]

{ #category : 'tests' }
BrkVersionReaderTest >> testReadsOnlyThePackagesItIsAskedFor [

	| version |
	version := BrkVersionReader readFolder: folder packages: #( 'Counter' ).
	self assert: version packageNames asArray equals: #( 'Counter' ).
	self assert: (version classNamed: #Integer) isNil
]

{ #category : 'tests' }
BrkVersionReaderTest >> testTellsThePackageThatFailsTwice [

	| reader version |
	reader := BrkUnsteadyReader new
		          failures: 2;
		          yourself.
	version := reader readFolder: folder.
	self assert: reader problems asArray equals: { ('Counter' -> 'The definition of a slot failed') }.
	self assert: (version definedClassNamed: #Counter) isNil
]

{ #category : 'tests' }
BrkVersionReaderTest >> testTellsThePackageThatItCannotRead [

	| reader |
	self write: 'Class { #name : ' to: 'code/Broken/Broken.class.st'.
	self write: 'Package { #name : ''Broken'' }' to: 'code/Broken/package.st'.
	reader := BrkVersionReader new.
	self assert: ((reader readFolder: folder) definedClassNamed: #Counter) isNotNil.
	self assert: reader problems size equals: 1
]

{ #category : 'private' }
BrkVersionReaderTest >> write: aString to: aPath [

	| file |
	file := folder resolveString: aPath.
	file parent ensureCreateDirectory.
	file writeStreamDo: [ :stream | stream nextPutAll: aString withUnixLineEndings ]
]
