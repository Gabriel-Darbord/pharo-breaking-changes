"
I run the tests of the old version against the code of the new one. The author changed the tests together with the code, so the new tests say nothing about a user, who still has the old expectations.

A test that already failed with the old code does not count. One that fails with the new code runs a second time, to put aside tests that do not always end in the same way.

A failure that no break explains is a change of behaviour.

	tests := BrkOldTests old: loadedOld new: loadedNew.
	tests explainWith: breaks.
	tests behaviourChanges
"
Class {
	#name : 'BrkOldTests',
	#superclass : 'Object',
	#instVars : [
		'old',
		'new',
		'oldResults',
		'newResults',
		'failures',
		'unstable'
	],
	#category : 'BreakingChanges-Behaviour',
	#package : 'BreakingChanges',
	#tag : 'Behaviour'
}

{ #category : 'instance creation' }
BrkOldTests class >> old: aLoadedVersion new: anotherLoadedVersion [

	^ self new setOld: aLoadedVersion new: anotherLoadedVersion
]

{ #category : 'accessing' }
BrkOldTests >> behaviourChanges [

	^ failures reject: [ :each | each isExplained ]
]

{ #category : 'private' }
BrkOldTests >> candidates [
	"A test that passed and is not there any more could not be loaded."

	^ (oldResults values select: [ :each | each passed ])
		  collect: [ :each |
				  newResults at: each name ifAbsent: [
						  BrkTestResult from: {
								  ('test' -> each name).
								  ('outcome' -> 'missing').
								  ('message' -> 'Pharo cannot load it with the new code') } asDictionary ] ]
		  thenSelect: [ :each | each failed ]
]

{ #category : 'accessing' }
BrkOldTests >> count [
	"How many tests passed with the old code. Only these say something."

	^ oldResults count: [ :each | each passed ]
]

{ #category : 'explaining' }
BrkOldTests >> explainWith: breaks [

	failures do: [ :each | each cause: (breaks detect: [ :break | break explains: each ] ifNone: [ nil ]) ]
]

{ #category : 'accessing' }
BrkOldTests >> failures [
	"The tests that passed with the old code and fail with the new one."

	^ failures
]

{ #category : 'private' }
BrkOldTests >> isOfUser: aClassName [
	"The classes of the tests are the only ones here that a user could have written."

	| class |
	class := old version definedClassNamed: (aClassName copyReplaceAll: ' class' with: '').
	^ class isNotNil and: [ class isTestClass or: [ old version isTestPackage: class packageName ] ]
]

{ #category : 'private' }
BrkOldTests >> jobWithTests: names from: aLoadedVersion [
	"The tests of aLoadedVersion take the place of the ones in the image. Nil leaves them."

	| classes job |
	classes := self testClasses.
	job := OrderedCollection new.
	job
		add: 'testClasses' -> (classes collect: [ :each | each name asString ] as: Array);
		add: 'only' -> names asArray.
	aLoadedVersion ifNil: [ ^ job asArray ].
	job
		add: 'folder' -> aLoadedVersion version sourceFolder fullName;
		add: 'testPackages' -> (aLoadedVersion packageNames select: [ :each | aLoadedVersion version isTestPackage: each ]) asArray;
		add: 'mixedPackages' -> (self mixedPackagesOf: aLoadedVersion).
	^ job asArray
]

{ #category : 'private' }
BrkOldTests >> mixedPackagesOf: aLoadedVersion [
	"Test classes that live between ordinary classes, by their package."

	| packages |
	packages := OrderedDictionary new.
	self testClasses do: [ :each |
			(aLoadedVersion version isTestPackage: each packageName) ifFalse: [
				(packages at: each packageName asString ifAbsentPut: [ OrderedCollection new ]) add: each name asString ] ].
	packages keysDo: [ :each | packages at: each put: (packages at: each) asArray ].
	^ packages
]

{ #category : 'private' }
BrkOldTests >> repeat: candidates for: seconds [

	| names again before |
	names := candidates collect: [ :each | each name ] as: Array.
	again := new runTests: (self jobWithTests: names from: old) for: seconds.
	before := old runTests: (self jobWithTests: names from: nil) for: seconds.
	candidates do: [ :each |
			| second |
			second := again at: each name ifAbsent: [ each ].
			(second failed and: [ (before at: each name ifAbsent: [ each ]) passed ])
				ifTrue: [ failures add: second ]
				ifFalse: [ unstable add: each name ] ]
]

{ #category : 'accessing' }
BrkOldTests >> requiredMessages [
	"What the new code sends to an object of a user that does not understand it. A break that is known already comes first, so ask me after `explainWith:`."

	| breaks |
	breaks := OrderedCollection new.
	self behaviourChanges do: [ :each |
			(each receiver isNotNil and: [ (self isOfUser: each receiver) and: [ breaks noneSatisfy: [ :break | break explains: each ] ] ])
				ifTrue: [ breaks add: (BrkMessageRequired from: each) ] ].
	^ breaks
]

{ #category : 'running' }
BrkOldTests >> run: seconds [

	| candidates |
	oldResults := old runTests: (self jobWithTests: #(  ) from: nil) for: seconds.
	newResults := new runTests: (self jobWithTests: #(  ) from: old) for: seconds.
	candidates := self candidates.
	candidates ifEmpty: [ ^ self ].
	self repeat: candidates for: seconds
]

{ #category : 'initialization' }
BrkOldTests >> setOld: aLoadedVersion new: anotherLoadedVersion [

	old := aLoadedVersion.
	new := anotherLoadedVersion.
	oldResults := Dictionary new.
	newResults := Dictionary new.
	failures := OrderedCollection new.
	unstable := OrderedCollection new
]

{ #category : 'private' }
BrkOldTests >> testClasses [

	| packages |
	packages := old packageNames.
	^ (old version classes select: [ :each | each isTestClass and: [ packages includes: each packageName ] ]) sorted: [ :a :b |
		  a name <= b name ]
]

{ #category : 'accessing' }
BrkOldTests >> unstable [
	"The names of the tests that failed only once."

	^ unstable
]
