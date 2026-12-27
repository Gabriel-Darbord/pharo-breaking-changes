"
I read a version of a project from its folder. Pharo reads the Tonel files; I keep only what a comparison needs.

	BrkVersionReader readFolder: '/path/to/project' asFileReference
"
Class {
	#name : 'BrkVersionReader',
	#superclass : 'Object',
	#instVars : [
		'problems',
		'wantedPackages'
	],
	#category : 'BreakingChanges-Model',
	#package : 'BreakingChanges',
	#tag : 'Model'
}

{ #category : 'reading' }
BrkVersionReader class >> readFolder: aFileReference [

	^ self new readFolder: aFileReference
]

{ #category : 'reading' }
BrkVersionReader class >> readFolder: aFileReference packages: packageNames [
	"Read only these packages. A project can have packages for another Smalltalk, which no user of Pharo has."

	^ self new
		  onlyPackages: packageNames;
		  readFolder: aFileReference
]

{ #category : 'reading' }
BrkVersionReader class >> sourceFolderIn: aFileReference [
	"The folder of the packages of a project."

	^ self new sourceFolderIn: aFileReference
]

{ #category : 'private' }
BrkVersionReader >> candidateFoldersIn: aFileReference [
	"The folder itself, its folders, and theirs."

	| children |
	children := aFileReference directories reject: [ :each | each basename beginsWith: '.' ].
	^ { aFileReference } , children , (children flatCollect: [ :each | each directories ])
]

{ #category : 'private' }
BrkVersionReader >> declaredSourceFolderIn: aFileReference [

	| file declared |
	file := aFileReference / '.project'.
	file exists ifFalse: [ ^ nil ].
	declared := [ (STON fromString: file contents) at: 'srcDirectory' ifAbsent: [ nil ] ]
		            on: Error
		            do: [ :error | nil ].
	^ declared ifNotNil: [ aFileReference resolveString: declared ]
]

{ #category : 'private' }
BrkVersionReader >> definitionsOf: aPackageName in: aFileReference [
	"Pharo evaluates the definition of a slot whose class it does not have. This can fail at random, and a version without one of its packages hides breaks. So read the package once more before it counts as a problem."

	^ [ self readDefinitionsOf: aPackageName in: aFileReference ]
		  on: Error
		  do: [ :error | error return: (self readDefinitionsOf: aPackageName in: aFileReference) ]
]

{ #category : 'initialization' }
BrkVersionReader >> initialize [

	super initialize.
	problems := OrderedCollection new
]

{ #category : 'accessing' }
BrkVersionReader >> onlyPackages: aCollection [

	wantedPackages := aCollection asSet
]

{ #category : 'private' }
BrkVersionReader >> packageFoldersIn: aFileReference [

	aFileReference exists ifFalse: [ ^ #(  ) ].
	^ aFileReference directories select: [ :each | (each / 'package.st') exists ]
]

{ #category : 'private' }
BrkVersionReader >> packagesIn: aFileReference [

	| names |
	names := (self packageFoldersIn: aFileReference) collect: [ :each | each basename ].
	wantedPackages ifNotNil: [ names := names select: [ :each | wantedPackages includes: each ] ].
	^ names sorted
]

{ #category : 'accessing' }
BrkVersionReader >> problems [
	"The packages that Pharo could not read, with the reason."

	^ problems
]

{ #category : 'private' }
BrkVersionReader >> readDefinitionsOf: aPackageName in: aFileReference [

	| repository |
	repository := TonelRepository new
		              directory: aFileReference;
		              yourself.
	^ (repository versionFromFileNamed: aPackageName) snapshot definitions
]

{ #category : 'reading' }
BrkVersionReader >> readFolder: aFileReference [

	| version source |
	source := self sourceFolderIn: aFileReference.
	version := BrkVersion new
		           folder: aFileReference;
		           sourceFolder: source;
		           label: aFileReference basename;
		           packageNames: (self packagesIn: source);
		           yourself.
	self readPackagesOf: version.
	^ version
]

{ #category : 'private' }
BrkVersionReader >> readPackagesOf: aVersion [

	aVersion packageNames do: [ :each |
			[ (self definitionsOf: each in: aVersion sourceFolder) do: [ :definition | aVersion addDefinition: definition in: each ] ]
				on: Error
				do: [ :error | problems add: each -> error messageText ] ]
]

{ #category : 'private' }
BrkVersionReader >> sourceFolderIn: aFileReference [
	"The file `.project` names the folder. Without it, look for the packages."

	aFileReference exists ifFalse: [ BrkError signal: ('There is no folder {1}' format: { aFileReference fullName }) ].
	(self declaredSourceFolderIn: aFileReference) ifNotNil: [ :declared |
		(self packageFoldersIn: declared) ifNotEmpty: [ ^ declared ] ].
	^ (self candidateFoldersIn: aFileReference)
		  detect: [ :each | (self packageFoldersIn: each) isNotEmpty ]
		  ifNone: [ BrkError signal: ('There is no package in the format Tonel in {1}' format: { aFileReference fullName }) ]
]
