"
I say what is public in a version. Pharo has no rule for that, so I follow what projects do. The page `docs/public.md` compares my rules with others.

- What the settings of the project say comes first.
- Examples are internal.
- A method that the tests, the examples or the documentation use is public.
- Any other method is internal when its protocol has the word `private`, when only a tool calls it, such as a page of the inspector, and when its name starts with `initialize`.
- A slot, a class variable or a pool is internal, unless the project itself uses it from a subclass. A user cannot see it in another way.
- All the rest is public.

	(BrkVisibilityRules version: oldVersion settings: BrkSettings new) visibilityOfMethod: aMethod
"
Class {
	#name : 'BrkVisibilityRules',
	#superclass : 'Object',
	#instVars : [
		'version',
		'settings',
		'finder'
	],
	#category : 'BreakingChanges-Visibility',
	#package : 'BreakingChanges',
	#tag : 'Visibility'
}

{ #category : 'instance creation' }
BrkVisibilityRules class >> version: aVersion settings: someSettings [

	^ self new setVersion: aVersion settings: someSettings
]

{ #category : 'private' }
BrkVisibilityRules >> isExamplePackage: aPackageName [

	^ ('-' split: aPackageName) anySatisfy: [ :each | #( 'Example' 'Examples' 'Demo' 'Demos' 'Help' ) includes: each ]
]

{ #category : 'private' }
BrkVisibilityRules >> reasonToHide: aMethod [
	"Nil when nothing says that the method is for the project alone."

	(aMethod protocol includesSubstring: 'private' caseSensitive: false) ifTrue: [ ^ 'it is in a private protocol' ].
	aMethod isExample ifTrue: [ ^ 'it is an example' ].
	aMethod isForTools ifTrue: [ ^ 'only a tool of Pharo calls it' ].
	aMethod isInitialization ifTrue: [ ^ 'an object calls it only on itself, when it is made' ].
	^ nil
]

{ #category : 'private' }
BrkVisibilityRules >> saidBySettings: names [
	"Nil when the project says nothing about them."

	(settings isPublic: names) ifTrue: [ ^ BrkVisibility public: 'the project says so' ].
	(settings isInternal: names) ifTrue: [ ^ BrkVisibility internal: 'the project says so' ].
	^ nil
]

{ #category : 'initialization' }
BrkVisibilityRules >> setVersion: aVersion settings: someSettings [

	version := aVersion.
	settings := someSettings.
	finder := BrkSnippetFinder on: aVersion
]

{ #category : 'private' }
BrkVisibilityRules >> subclassOf: aClass whoseMethods: aBlock use: names [
	"The block gives the methods of a class that can see the variable."

	^ version classes
		  detect: [ :each |
			  (each inheritsFrom: aClass name) and: [
				  (aBlock value: each) anySatisfy: [ :method | method variableNames includesAny: names ] ] ]
		  ifNone: [ nil ]
]

{ #category : 'private' }
BrkVisibilityRules >> variablesBehind: aName [
	"Code does not name a pool, only the variables in it."

	^ (version definedClassNamed: aName)
		  ifNil: [ { aName asString } ]
		  ifNotNil: [ :pool | pool classVariables collect: [ :each | each asString ] ]
]

{ #category : 'private' }
BrkVisibilityRules >> visibilityInPackage: aPackageName [

	^ (self isExamplePackage: aPackageName)
		  ifTrue: [ BrkVisibility internal: 'its package holds examples' ]
		  ifFalse: [ BrkVisibility public: 'classes are public' ]
]

{ #category : 'visibility' }
BrkVisibilityRules >> visibilityOfClass: aClass [

	| names |
	names := {
		         aClass packageName.
		         aClass name }.
	^ (self saidBySettings: names) ifNil: [ self visibilityInPackage: aClass packageName ]
]

{ #category : 'visibility' }
BrkVisibilityRules >> visibilityOfClassSlot: aName in: aClass [
	"Only the class side of a subclass can see it."

	^ self
		  visibilityOfVariableIn: aClass
		  usedBy: (self subclassOf: aClass whoseMethods: [ :each | each methodsOnClassSide: true ] use: { aName asString })
]

{ #category : 'visibility' }
BrkVisibilityRules >> visibilityOfMethod: aMethod [

	(self saidBySettings: {
			 aMethod packageName.
			 aMethod className.
			 aMethod name }) ifNotNil: [ :said | ^ said ].
	(self isExamplePackage: aMethod packageName) ifTrue: [ ^ self visibilityInPackage: aMethod packageName ].
	(finder usesOf: aMethod selector) ifNotEmpty: [ :uses |
		^ BrkVisibility public: ('{1} uses a method of this name' format: { uses first value value }) ].
	^ (self reasonToHide: aMethod)
		  ifNil: [ BrkVisibility public: 'nothing says that it is private' ]
		  ifNotNil: [ :reason | BrkVisibility internal: reason ]
]

{ #category : 'visibility' }
BrkVisibilityRules >> visibilityOfVariable: aName in: aClass [

	^ self
		  visibilityOfVariableIn: aClass
		  usedBy: (self subclassOf: aClass whoseMethods: [ :each | each methods ] use: (self variablesBehind: aName))
]

{ #category : 'private' }
BrkVisibilityRules >> visibilityOfVariableIn: aClass usedBy: aSubclass [

	(self saidBySettings: {
			 aClass packageName.
			 aClass name }) ifNotNil: [ :said | ^ said ].
	^ aSubclass
		  ifNil: [ BrkVisibility internal: 'no subclass in the project uses it' ]
		  ifNotNil: [ :class | BrkVisibility public: ('the subclass `{1}` uses it' format: { class name }) ]
]
