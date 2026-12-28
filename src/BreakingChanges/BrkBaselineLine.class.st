"
I am one line of a baseline, in one version of a repository of GitHub. `role` says why the line matters.

	(BrkBaselineLine in: 'o/a' at: 'v1.0.0')
		path: 'src/BaselineOfA/BaselineOfA.class.st' number: 12 text: '	repository: ''github://o/b:main''';
		url
"
Class {
	#name : 'BrkBaselineLine',
	#superclass : 'Object',
	#instVars : [
		'repository',
		'version',
		'path',
		'number',
		'text',
		'role'
	],
	#category : 'BreakingChanges-Ready',
	#package : 'BreakingChanges',
	#tag : 'Ready'
}

{ #category : 'instance creation' }
BrkBaselineLine class >> for: aPlace in: aFolder [
	"The lines that the worker describes. `aFolder` has the clones. The first way to find a line that finds one wins, and a baseline that says the same thing many times is not listed in full."

	| name project ref texts found |
	name := aPlace at: 'repository'.
	(name beginsWith: 'github://') ifFalse: [ ^ #(  ) ].
	name := name allButFirst: 'github://' size.
	project := BrkGitProject in: aFolder / name.
	ref := #( 'refs/tags/' 'refs/remotes/origin/' )
		       collect: [ :each | each , (aPlace at: 'read') ]
		       thenSelect: [ :each | (project commitNamed: each) isNotNil ].
	ref ifEmpty: [ ^ #(  ) ].
	texts := aPlace at: 'texts'.
	(self patternsFor: (aPlace at: 'project')) do: [ :patterns |
		texts do: [ :each |
			found := project linesWith: each at: ref first in: patterns.
			found ifNotEmpty: [
				^ (found first: (found size min: 3)) collect: [ :line |
					  (self in: name at: (aPlace at: 'read'))
						  path: line first number: line second text: line third;
						  role: (aPlace at: 'does');
						  yourself ] ] ] ].
	^ #(  )
]

{ #category : 'instance creation' }
BrkBaselineLine class >> in: aRepositoryName at: aVersionName [

	^ self new setRepository: aRepositoryName version: aVersionName
]

{ #category : 'private' }
BrkBaselineLine class >> patternsFor: aProjectName [
	"The files of the baseline in Tonel and in FileTree. A baseline can also inherit the line from another one."

	^ {
		  {
			  (':(glob)**/BaselineOf{1}.class.st' format: { aProjectName }).
			  (':(glob)**/BaselineOf{1}.class/**' format: { aProjectName }) }.
		  { '*BaselineOf*' } }
]

{ #category : 'converting' }
BrkBaselineLine >> asJSON [

	^ OrderedDictionary new
		  at: 'repository' put: repository;
		  at: 'version' put: version;
		  at: 'path' put: path;
		  at: 'line' put: number;
		  at: 'text' put: text;
		  at: 'does' put: role;
		  at: 'url' put: self url;
		  yourself
]

{ #category : 'accessing' }
BrkBaselineLine >> number [

	^ number
]

{ #category : 'accessing' }
BrkBaselineLine >> path [

	^ path
]

{ #category : 'initialization' }
BrkBaselineLine >> path: aPath number: anInteger text: aString [

	path := aPath.
	number := anInteger.
	text := aString trimBoth
]

{ #category : 'printing' }
BrkBaselineLine >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self url;
		nextPut: $)
]

{ #category : 'accessing' }
BrkBaselineLine >> repository [
	"`owner/name`."

	^ repository
]

{ #category : 'accessing' }
BrkBaselineLine >> role [

	^ role
]

{ #category : 'accessing' }
BrkBaselineLine >> role: aString [
	"What the line does, such as `asks for it`."

	role := aString
]

{ #category : 'initialization' }
BrkBaselineLine >> setRepository: aRepositoryName version: aVersionName [

	repository := aRepositoryName.
	version := aVersionName
]

{ #category : 'accessing' }
BrkBaselineLine >> text [

	^ text
]

{ #category : 'accessing' }
BrkBaselineLine >> url [

	^ 'https://github.com/{1}/blob/{2}/{3}#L{4}' format: {
		  repository.
		  version.
		  (path copyReplaceAll: ' ' with: '%20').
		  number }
]

{ #category : 'accessing' }
BrkBaselineLine >> version [
	"A tag or a branch."

	^ version
]
