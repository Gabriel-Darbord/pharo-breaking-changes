"
I am one version of a project, read from its folder of Tonel files. Nothing of it is loaded in this image.

	version := BrkVersionReader readFolder: '/path/to/project' asFileReference.
	(version classNamed: 'Counter') methods
"
Class {
	#name : 'BrkVersion',
	#superclass : 'Object',
	#instVars : [
		'label',
		'folder',
		'sourceFolder',
		'packageNames',
		'classes'
	],
	#category : 'BreakingChanges-Model',
	#package : 'BreakingChanges',
	#tag : 'Model'
}

{ #category : 'adding' }
BrkVersion >> addDefinition: aDefinition in: aPackageName [
	"A package also has definitions of itself, which say nothing to a user."

	aDefinition isClassDefinition ifTrue: [
		^ (self ensureClassNamed: aDefinition className) readDefinition: aDefinition in: aPackageName ].
	aDefinition isMethodDefinition ifTrue: [
			(self ensureClassNamed: aDefinition className) addMethod: ((BrkMethod definition: aDefinition)
					 packageName: aPackageName;
					 yourself) ]
]

{ #category : 'accessing' }
BrkVersion >> baselines [

	^ self classes select: [ :each | each name beginsWith: 'BaselineOf' ]
]

{ #category : 'accessing' }
BrkVersion >> classNamed: aClassName [
	"Nil when I neither define it nor add methods to it."

	^ classes at: aClassName asSymbol ifAbsent: [ nil ]
]

{ #category : 'accessing' }
BrkVersion >> classes [
	"The classes and traits that I define."

	^ classes values reject: [ :each | each isExternal ]
]

{ #category : 'accessing' }
BrkVersion >> classesWithMethods [
	"Mine, and those of others that I add methods to."

	^ classes values
]

{ #category : 'accessing' }
BrkVersion >> definedClassNamed: aClassName [
	"Nil when I do not define it."

	^ (self classNamed: aClassName) ifNotNil: [ :class |
			  class isExternal
				  ifTrue: [ nil ]
				  ifFalse: [ class ] ]
]

{ #category : 'accessing' }
BrkVersion >> documentationFiles [
	"The Markdown files that a user reads. A changelog also names what is gone, so it is left out."

	folder ifNil: [ ^ #(  ) ].
	^ (folder allChildrenMatching: '*.md') reject: [ :each |
			  | name |
			  name := each basename asLowercase.
			  #( 'change' 'history' 'release' 'migrat' ) anySatisfy: [ :word | name includesSubstring: word ] ]
]

{ #category : 'adding' }
BrkVersion >> ensureClassNamed: aClassName [

	^ classes at: aClassName asSymbol ifAbsentPut: [ BrkClass new setName: aClassName asSymbol version: self ]
]

{ #category : 'accessing' }
BrkVersion >> extendedClasses [
	"The classes of others that I add methods to."

	^ classes values select: [ :each | each isExternal ]
]

{ #category : 'accessing' }
BrkVersion >> folder [

	^ folder
]

{ #category : 'accessing' }
BrkVersion >> folder: aFileReference [

	folder := aFileReference
]

{ #category : 'initialization' }
BrkVersion >> initialize [

	super initialize.
	label := ''.
	packageNames := #(  ).
	classes := Dictionary new
]

{ #category : 'testing' }
BrkVersion >> isTestPackage: aPackageName [
	"The rule of VisibilityDeductor: one of the words between the dashes is Test or Tests. A package such as `Counter-Testing` can hold tools for the tests of a user."

	^ ('-' split: aPackageName) includesAny: #( 'Test' 'Tests' )
]

{ #category : 'accessing' }
BrkVersion >> label [
	"What the author calls me: a tag, a commit or a folder."

	^ label
]

{ #category : 'accessing' }
BrkVersion >> label: aString [

	label := aString
]

{ #category : 'accessing' }
BrkVersion >> methods [

	^ classes values flatCollect: [ :each | each methods ]
]

{ #category : 'accessing' }
BrkVersion >> packageNames [

	^ packageNames
]

{ #category : 'accessing' }
BrkVersion >> packageNames: aCollection [

	packageNames := aCollection
]

{ #category : 'printing' }
BrkVersion >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: label;
		nextPut: $)
]

{ #category : 'accessing' }
BrkVersion >> sourceFolder [
	"The folder of the packages, often `src`."

	^ sourceFolder
]

{ #category : 'accessing' }
BrkVersion >> sourceFolder: aFileReference [

	sourceFolder := aFileReference
]
