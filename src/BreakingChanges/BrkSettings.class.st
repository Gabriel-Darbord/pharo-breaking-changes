"
I am what a project says about itself in its file `.breaking-changes.ston`:

	{
		'baseline' : 'Counter',
		'groups' : [ 'Core', 'Tests' ],
		'public' : [ 'Counter>>#privateButUsed' ],
		'internal' : [ 'Counter-Internals', 'CtrCache', 'Counter>>#reset*' ]
	}

A name is one of a package, a class or a method, and a star stands for any text. The name of a class also covers its methods and its slots, and the name of a package covers its classes. `public` wins over `internal`.

	(BrkSettings readFolder: 'my-project' asFileReference) isInternal: #( 'CtrCache' )
"
Class {
	#name : 'BrkSettings',
	#superclass : 'Object',
	#instVars : [
		'publicNames',
		'internalNames',
		'baselineName',
		'groups'
	],
	#category : 'BreakingChanges-Visibility',
	#package : 'BreakingChanges',
	#tag : 'Visibility'
}

{ #category : 'accessing' }
BrkSettings class >> fileName [

	^ '.breaking-changes.ston'
]

{ #category : 'instance creation' }
BrkSettings class >> from: aDictionary [

	^ self new setDictionary: aDictionary
]

{ #category : 'instance creation' }
BrkSettings class >> readFolder: aFileReference [
	"A project without the file has no settings."

	| file |
	file := aFileReference / self fileName.
	file exists ifFalse: [ ^ self new ].
	^ [ self from: (STON fromString: file contents) ]
		  on: Error
		  do: [ :error |
				  BrkError signal: ('The file {1} cannot be read: {2}' format: {
							   self fileName.
							   error messageText }) ]
]

{ #category : 'accessing' }
BrkSettings >> baselineName [

	^ baselineName
]

{ #category : 'accessing' }
BrkSettings >> groups [

	^ groups
]

{ #category : 'initialization' }
BrkSettings >> initialize [

	super initialize.
	publicNames := #(  ).
	internalNames := #(  )
]

{ #category : 'private' }
BrkSettings >> is: names among: patterns [

	^ patterns anySatisfy: [ :pattern | names anySatisfy: [ :name | self name: name matches: pattern ] ]
]

{ #category : 'testing' }
BrkSettings >> isInternal: names [
	"The names go from the package to the method. One of them is enough."

	^ self is: names among: internalNames
]

{ #category : 'testing' }
BrkSettings >> isPublic: names [

	^ self is: names among: publicNames
]

{ #category : 'private' }
BrkSettings >> name: aName matches: aPattern [
	"`match:` gives a meaning to a hash, which is in the name of each method."

	| parts rest |
	(aPattern includes: $*) ifFalse: [ ^ aName asString = aPattern asString ].
	parts := '*' split: aPattern.
	(aName beginsWith: parts first) ifFalse: [ ^ false ].
	rest := aName asString allButFirst: parts first size.
	(parts copyFrom: 2 to: parts size - 1) do: [ :each |
			| index |
			index := each isEmpty
				         ifTrue: [ 1 ]
				         ifFalse: [ rest findString: each ].
			index = 0 ifTrue: [ ^ false ].
			rest := rest allButFirst: index + each size - 1 ].
	^ rest endsWith: parts last
]

{ #category : 'initialization' }
BrkSettings >> setDictionary: aDictionary [

	publicNames := aDictionary at: 'public' ifAbsent: [ #(  ) ].
	internalNames := aDictionary at: 'internal' ifAbsent: [ #(  ) ].
	baselineName := aDictionary at: 'baseline' ifAbsent: [ nil ].
	groups := aDictionary at: 'groups' ifAbsent: [ nil ]
]
