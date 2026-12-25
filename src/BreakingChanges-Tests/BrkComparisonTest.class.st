"
Each test plants one change. Where a harmless change looks like it, a second test plants that one and expects no break.
"
Class {
	#name : 'BrkComparisonTest',
	#superclass : 'TestCase',
	#instVars : [
		'old',
		'new'
	],
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'private' }
BrkComparisonTest >> assertOneBreak: aSentence [

	self assert: self breaks size equals: 1.
	self assert: self breaks first sentence equals: aSentence.
	^ self breaks first
]

{ #category : 'private' }
BrkComparisonTest >> breaks [

	^ (BrkComparison old: old version new: new version) breaks
]

{ #category : 'private' }
BrkComparisonTest >> onBoth: aBlock [

	aBlock
		value: old;
		value: new
]

{ #category : 'running' }
BrkComparisonTest >> setUp [

	super setUp.
	old := BrkVersionBuilder new.
	new := BrkVersionBuilder new
]

{ #category : 'tests - methods' }
BrkComparisonTest >> testAbstractMethodAdded [

	self onBoth: [ :builder |
			builder
				class: #Counter;
				method: 'step ^ self subclassResponsibility' in: #Counter ].
	new method: 'limit ^ self subclassResponsibility' in: #Counter.
	self assertOneBreak: 'Each subclass must now write the new method `Counter>>#limit`'
]

{ #category : 'tests' }
BrkComparisonTest >> testAdded [

	self onBoth: [ :builder | builder class: #Counter ].
	new
		method: 'reset count := 0' in: #Counter;
		method: 'check ^ count' in: #Counter protocol: 'private';
		class: #Clock;
		method: 'tick ^ 1' in: #Clock;
		package: 'Counter-Tests';
		class: #CounterTest superclass: #TestCase.
	self assert: (BrkComparison old: old version new: new version) added asArray equals: #( 'Clock' 'Counter>>#reset' )
]

{ #category : 'tests - methods' }
BrkComparisonTest >> testBlockCulledIsNoBreak [

	self onBoth: [ :builder | builder class: #Counter ].
	old method: 'do: aBlock aBlock value: 1' in: #Counter.
	new method: 'do: aBlock aBlock cull: 1 cull: 2' in: #Counter.
	self assertEmpty: self breaks
]

{ #category : 'tests - methods' }
BrkComparisonTest >> testBlockGetsMoreValues [

	self onBoth: [ :builder | builder class: #Counter ].
	old method: 'do: aBlock aBlock value: 1' in: #Counter.
	new method: 'do: aBlock aBlock value: 1 value: 2' in: #Counter.
	self assertOneBreak: '`Counter>>#do:` now gives 2 values to its block `aBlock`, and gave 1'
]

{ #category : 'tests - classes' }
BrkComparisonTest >> testClassPutBetweenIsNoBreak [

	self onBoth: [ :builder | builder class: #Base ].
	old class: #Counter superclass: #Base.
	new
		class: #Middle superclass: #Base;
		class: #Counter superclass: #Middle.
	self assertEmpty: self breaks
]

{ #category : 'tests - classes' }
BrkComparisonTest >> testClassRemoved [

	old class: #Counter.
	self assertOneBreak: 'The class `Counter` is gone'
]

{ #category : 'tests - classes' }
BrkComparisonTest >> testClassRenamed [

	| break |
	old
		class: #Counter;
		method: 'increment ^ count := count + 1' in: #Counter;
		method: 'reset count := 0' in: #Counter.
	new
		class: #Tally;
		method: 'increment ^ count := count + 1' in: #Tally;
		method: 'reset count := 0' in: #Tally.
	break := self assertOneBreak: 'The class `Counter` has the new name `Tally`'.
	self assert: break replacement isAutomatic.
	self assert: break replacement newPattern equals: 'Tally'
]

{ #category : 'tests - variables' }
BrkComparisonTest >> testClassVariableRemoved [

	old class: #Counter superclass: #Object with: [ :definition | definition classVarNames: #( Current ) ].
	new class: #Counter.
	self assertOneBreak: '`Counter` no longer has the class variable `Current`'
]

{ #category : 'tests - classes' }
BrkComparisonTest >> testClassWithOtherMethodsIsNotARename [

	old
		class: #Counter;
		method: 'increment ^ count := count + 1' in: #Counter.
	new
		class: #Printer;
		method: 'print ^ 3' in: #Printer.
	self assertOneBreak: 'The class `Counter` is gone'
]

{ #category : 'tests - methods' }
BrkComparisonTest >> testExceptionChanged [

	self onBoth: [ :builder |
			builder
				class: #CounterError superclass: #Error;
				class: #Counter ].
	old method: 'fail ^ CounterError signal: ''full''' in: #Counter.
	new method: 'fail ^ NotFound signal: ''full''' in: #Counter.
	self assertOneBreak: '`Counter>>#fail` no longer signals `CounterError`. It signals `NotFound`'
]

{ #category : 'tests - methods' }
BrkComparisonTest >> testExceptionWithSubclassIsNoBreak [

	self onBoth: [ :builder |
			builder
				class: #CounterError superclass: #Error;
				class: #CounterFull superclass: #CounterError;
				class: #Counter ].
	old method: 'fail ^ CounterError signal: ''full''' in: #Counter.
	new method: 'fail ^ CounterFull new signal: ''full''' in: #Counter.
	self assertEmpty: self breaks
]

{ #category : 'tests - methods' }
BrkComparisonTest >> testExtensionMethodRemoved [

	old method: 'asCounter ^ Counter from: self' in: #Integer protocol: '*Counter'.
	self assertOneBreak: '`Integer>>#asCounter` is gone'
]

{ #category : 'tests - classes' }
BrkComparisonTest >> testManifestIsNotCompared [

	old class: #ManifestCounter superclass: #PackageManifest.
	new class: #ManifestClock superclass: #PackageManifest.
	self assertEmpty: self breaks.
	self assertEmpty: (BrkComparison old: old version new: new version) added
]

{ #category : 'tests - replacements' }
BrkComparisonTest >> testMethodDeprecatedIsNoBreak [

	self onBoth: [ :builder | builder class: #Counter ].
	old method: 'plus: aNumber ^ self add: aNumber' in: #Counter.
	new method: 'plus: aNumber self deprecated: ''Use add:''. ^ self add: aNumber' in: #Counter.
	self assertEmpty: self breaks.
	self assert: (BrkComparison old: old version new: new version) deprecations size equals: 1
]

{ #category : 'tests - methods' }
BrkComparisonTest >> testMethodMadeAbstract [

	self onBoth: [ :builder | builder class: #Counter ].
	old method: 'step ^ 1' in: #Counter.
	new method: 'step ^ self subclassResponsibility' in: #Counter.
	self assertOneBreak: 'Each subclass must now write the method `Counter>>#step`, which had code'
]

{ #category : 'tests - methods' }
BrkComparisonTest >> testMethodMovedToTraitIsNoBreak [

	old
		class: #Counter;
		method: 'reset count := 0' in: #Counter.
	new
		trait: #TReset;
		method: 'reset count := 0' in: #TReset;
		class: #Counter superclass: #Object traits: 'TReset'.
	self assertEmpty: self breaks
]

{ #category : 'tests - methods' }
BrkComparisonTest >> testMethodMovedUpIsNoBreak [

	self onBoth: [ :builder |
			builder
				class: #Base;
				class: #Counter superclass: #Base ].
	old method: 'reset count := 0' in: #Counter.
	new method: 'reset count := 0' in: #Base.
	self assertEmpty: self breaks
]

{ #category : 'tests - methods' }
BrkComparisonTest >> testMethodOfClassSideRemoved [

	self onBoth: [ :builder |
			builder
				class: #Counter;
				method: 'from: aNumber ^ self' in: #Counter ].
	old classMethod: 'from: aNumber ^ self new' in: #Counter.
	self assertOneBreak: '`Counter class>>#from:` is gone'
]

{ #category : 'tests - methods' }
BrkComparisonTest >> testMethodRemoved [

	self onBoth: [ :builder | builder class: #Counter ].
	old method: 'reset count := 0' in: #Counter.
	self assertOneBreak: '`Counter>>#reset` is gone'
]

{ #category : 'tests - variables' }
BrkComparisonTest >> testPoolRemoved [

	old class: #Counter superclass: #Object with: [ :definition | definition poolDictionaryNames: #( ChronologyConstants ) ].
	new class: #Counter.
	self assertOneBreak: '`Counter` no longer has the pool `ChronologyConstants`'
]

{ #category : 'tests - replacements' }
BrkComparisonTest >> testReplacementOfTheAuthor [

	| replacement |
	self onBoth: [ :builder | builder class: #Counter ].
	old
		method: 'plus: aNumber
			self deprecated: ''Use add:'' transformWith: ''`@receiver plus: `@arg'' -> ''`@receiver add: `@arg''.
			^ self add: aNumber'
		in: #Counter.
	replacement := (self assertOneBreak: '`Counter>>#plus:` is gone') replacement.
	self assert: replacement newPattern equals: '`@receiver add: `@arg'
]

{ #category : 'tests - replacements' }
BrkComparisonTest >> testReplacementWithOtherArgumentsIsNotAutomatic [

	| replacement |
	self onBoth: [ :builder |
			builder
				class: #Counter;
				class: #Clock ].
	old
		method: 'plus: aNumber ^ count := count + aNumber' in: #Counter;
		method: 'tick counter plus: 1' in: #Clock.
	new
		method: 'plus: aNumber limit: aLimit ^ count := count + aNumber min: aLimit' in: #Counter;
		method: 'tick counter plus: 1 limit: 60' in: #Clock.
	replacement := (self assertOneBreak: '`Counter>>#plus:` is gone') replacement.
	self assert: replacement selector equals: #plus:limit:.
	self deny: replacement isAutomatic
]

{ #category : 'tests - replacements' }
BrkComparisonTest >> testReplacementWithTheSameCode [

	| replacement |
	self onBoth: [ :builder | builder class: #Counter ].
	old method: 'plus: aNumber "Old." ^ count := count + aNumber' in: #Counter.
	new method: 'add: anInteger ^ count := count + anInteger' in: #Counter.
	replacement := (self assertOneBreak: '`Counter>>#plus:` is gone') replacement.
	self assert: replacement selector equals: #add:.
	self assert: replacement pattern equals: '`@receiver plus: `@argument1'.
	self assert: replacement newPattern equals: '`@receiver add: `@argument1'
]

{ #category : 'tests - variables' }
BrkComparisonTest >> testSlotMovedUpIsNoBreak [

	old
		class: #Base;
		class: #Counter superclass: #Base slots: #( count ).
	new
		class: #Base superclass: #Object slots: #( count );
		class: #Counter superclass: #Base.
	self assertEmpty: self breaks
]

{ #category : 'tests - variables' }
BrkComparisonTest >> testSlotRemoved [

	old class: #Counter superclass: #Object slots: #( count step ).
	new class: #Counter superclass: #Object slots: #( count ).
	self assertOneBreak: '`Counter` no longer has the slot `step`'
]

{ #category : 'tests - classes' }
BrkComparisonTest >> testSuperclassLostWithItsMethods [

	| break |
	self onBoth: [ :builder |
			builder
				class: #Base;
				method: 'size ^ 3' in: #Base ].
	old class: #Counter superclass: #Base.
	new class: #Counter.
	break := self assertOneBreak: '`Counter` no longer inherits from `Base`, and loses 1 of its methods'.
	self assert: (break lostMethods collect: [ :each | each selector ] as: Array) equals: #( size )
]

{ #category : 'tests - classes' }
BrkComparisonTest >> testSuperclassOfPharoLost [

	old class: #Counter superclass: #Model.
	new class: #Counter superclass: #Object.
	self assertOneBreak: '`Counter` no longer inherits from `Model`'
]

{ #category : 'tests - classes' }
BrkComparisonTest >> testTestClassRemovedIsNoBreak [

	old
		package: 'Counter-Tests';
		class: #CounterTest superclass: #TestCase;
		class: #CounterMock.
	self assertEmpty: self breaks
]

{ #category : 'tests - classes' }
BrkComparisonTest >> testTraitLost [

	self onBoth: [ :builder |
			builder
				trait: #TCount;
				method: 'count ^ 3 + 4' in: #TCount ].
	old class: #Counter superclass: #Object traits: 'TCount'.
	new class: #Counter.
	self assertOneBreak: '`Counter` no longer inherits from `TCount`, and loses 1 of its methods'
]

{ #category : 'tests - classes' }
BrkComparisonTest >> testTraitTurnedIntoClass [

	old trait: #TCount.
	new class: #TCount.
	self assertOneBreak: 'The trait `TCount` is now a class'
]
