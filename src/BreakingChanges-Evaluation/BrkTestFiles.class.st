"
I find the test classes of a project in its Tonel files, for `BrkJudge`. I read the files as text, because the judge must not trust the reader of the tool.

	(BrkTestFiles in: 'v1/src' asFileReference) testClasses
"
Class {
	#name : 'BrkTestFiles',
	#superclass : 'Object',
	#instVars : [
		'folder',
		'superclasses',
		'files'
	],
	#category : 'BreakingChanges-Evaluation',
	#package : 'BreakingChanges-Evaluation'
}

{ #category : 'instance creation' }
BrkTestFiles class >> in: aFileReference [

	^ self new readFolder: aFileReference
]

{ #category : 'testing' }
BrkTestFiles >> defines: aClassName [

	^ files includesKey: aClassName
]

{ #category : 'testing' }
BrkTestFiles >> isOfTests: aClassName [

	^ (self isTestClass: aClassName) or: [
		  files at: aClassName ifPresent: [ :file | self isTestPackage: file parent ] ifAbsent: [ false ] ]
]

{ #category : 'testing' }
BrkTestFiles >> isTestClass: aClassName [
	"The superclass can come from another project. Then only its name can tell."

	| parent |
	parent := superclasses at: aClassName ifAbsent: [ ^ (aClassName endsWith: 'TestCase') or: [ aClassName endsWith: 'Test' ] ].
	^ self isTestClass: parent
]

{ #category : 'testing' }
BrkTestFiles >> isTestPackage: aFolder [
	"One word of its name says it, or it holds nothing but tests."

	| names |
	((aFolder basename findTokens: '-') anySatisfy: [ :each | #( 'Test' 'Tests' ) includes: each ]) ifTrue: [ ^ true ].
	names := (files select: [ :each | each parent = aFolder ]) keys.
	^ names isNotEmpty and: [ names allSatisfy: [ :each | self isTestClass: each ] ]
]

{ #category : 'initialization' }
BrkTestFiles >> readFile: aFileReference [

	| name |
	name := aFileReference basename copyUpTo: $..
	files at: name put: aFileReference.
	superclasses at: name put: (self superclassIn: aFileReference contents)
]

{ #category : 'initialization' }
BrkTestFiles >> readFolder: aFileReference [
	"A package is a folder in my folder, and a class is a file in it."

	folder := aFileReference.
	superclasses := Dictionary new.
	files := Dictionary new.
	folder directories do: [ :package |
			package files
				select: [ :each | #( '.class.st' '.trait.st' ) anySatisfy: [ :end | each basename endsWith: end ] ]
				thenDo: [ :each | self readFile: each ] ]
]

{ #category : 'private' }
BrkTestFiles >> superclassIn: aText [
	"`#superclass : 'TestCase',` or, in older files, `#superclass : #TestCase,`"

	| line |
	line := aText lines detect: [ :each | each trimBoth beginsWith: '#superclass' ] ifNone: [ ^ '' ].
	^ (line copyAfter: $:) select: [ :each | each isAlphaNumeric ]
]

{ #category : 'accessing' }
BrkTestFiles >> superclassOf: aClassName [

	^ superclasses at: aClassName ifAbsent: [ '' ]
]

{ #category : 'accessing' }
BrkTestFiles >> testClasses [

	^ files keys asArray sorted select: [ :each | self isTestClass: each ]
]

{ #category : 'accessing' }
BrkTestFiles >> testFilesElsewhere [
	"Test classes that live between the ordinary classes of a package."

	^ self testClasses collect: [ :each | files at: each ] thenReject: [ :each | self isTestPackage: each parent ]
]

{ #category : 'accessing' }
BrkTestFiles >> testPackages [

	^ folder directories select: [ :each | self isTestPackage: each ]
]
