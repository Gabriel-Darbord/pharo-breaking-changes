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
BrkComparisonTest >> conflictWhenUsing: aComposition andNow: anotherComposition [
	"As `usersOfTrait:andNow:`, with a second trait that has a method of the same name."

	self onBoth: [ :builder |
			builder
				trait: #TClock;
				method: 'reset ^ 12' in: #TClock ].
	self usersOfTrait: aComposition andNow: anotherComposition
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

{ #category : 'private' }
BrkComparisonTest >> snippetFailingWith: aMessage in: calls [
	"A snippet that works with the old version. The calls stand as Pharo writes them."

	| log |
	log := '{1}[31m{2}
{1}[0m{3}' format: {
			       Character escape asString.
			       aMessage.
			       (String cr join: calls) }.
	^ (BrkSnippet code: 'a use' origin: 'the test CounterTest>>#testUse')
		  oldRun: (BrkRun status: 0 log: '');
		  newRun: (BrkRun status: 1 log: log);
		  yourself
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

{ #category : 'tests - proofs' }
BrkComparisonTest >> testBlockArgumentsAreShownByAnObjectOfANewClass [
	"The old version answers a Counter where the new one answers a SmallCounter."

	| message |
	self onBoth: [ :builder | builder class: #Counter ].
	old method: 'do: aBlock aBlock value: 1' in: #Counter.
	new
		method: 'do: aBlock aBlock value: 1 value: 2' in: #Counter;
		class: #SmallCounter superclass: #Counter.
	message := 'ArgumentsCountMismatch: This block accepts 1 argument, but was called with 2 arguments.'.
	self assert: (self breaks first isShownBy: (self snippetFailingWith: message in: #( 'SmallCounter(Counter)>>do:' )))
]

{ #category : 'tests - proofs' }
BrkComparisonTest >> testBlockArgumentsAreShownByTheirOwnMethod [
	"The error only counts arguments."

	| break message |
	self onBoth: [ :builder |
			builder
				class: #Counter;
				class: #Clock ].
	old method: 'do: aBlock aBlock value: 1' in: #Counter.
	new method: 'do: aBlock aBlock value: 1 value: 2' in: #Counter.
	break := self breaks first.
	message := 'ArgumentsCountMismatch: This block accepts 1 argument, but was called with 2 arguments.'.
	self assert: (break isShownBy: (self
				  snippetFailingWith: message
				  in: #( 'FullBlockClosure(BlockClosure)>>numArgsError:' '[ ] in Counter>>do:' ))).
	self deny: (break isShownBy: (self
				  snippetFailingWith: message
				  in: #( 'FullBlockClosure(BlockClosure)>>numArgsError:' 'Clock>>do:' )))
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
BrkComparisonTest >> testClassSlotMovedUpIsNoBreak [

	old
		class: #Base;
		class: #Counter superclass: #Base with: [ :definition | definition classInstVarNames: #( current ) ].
	new
		class: #Base superclass: #Object with: [ :definition | definition classInstVarNames: #( current ) ];
		class: #Counter superclass: #Base.
	self assertEmpty: self breaks
]

{ #category : 'tests - variables' }
BrkComparisonTest >> testClassSlotRemoved [

	| break |
	old class: #Counter superclass: #Object with: [ :definition | definition classInstVarNames: #( current ) ].
	new class: #Counter.
	break := self assertOneBreak: '`Counter class` no longer has the slot `current`'.
	self assert: break kind equals: 'class-slot-removed'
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

{ #category : 'tests - proofs' }
BrkComparisonTest >> testExceptionIsShownByAnObjectOfANewClass [
	"The old version answers a Counter where the new one answers an object of another class. OwnCounter runs a method of its own. Clock and Timer were there before and become counters, and Timer had a method of this name: a use of a Timer says nothing about Counter."

	| shows |
	self onBoth: [ :builder |
			builder
				class: #CounterError superclass: #Error;
				class: #Counter ].
	old
		method: 'fail ^ CounterError signal: ''full''' in: #Counter;
		class: #Clock;
		class: #Timer;
		method: 'fail ^ CounterError signal: ''full''' in: #Timer.
	new
		method: 'fail ^ NotFound signal: ''full''' in: #Counter;
		class: #SmallCounter superclass: #Counter;
		class: #OwnCounter superclass: #Counter;
		method: 'fail ^ NotFound signal: ''full''' in: #OwnCounter;
		class: #Clock superclass: #Counter;
		class: #Timer superclass: #Counter.
	shows := [ :call |
		         (self breaks detect: [ :each | each subject = 'Counter>>#fail' ]) isShownBy:
			         (self snippetFailingWith: 'NotFound: full' in: { call }) ].
	self assert: (shows value: 'SmallCounter(Counter)>>fail').
	self assert: (shows value: 'Clock(Counter)>>fail').
	self deny: (shows value: 'OwnCounter>>fail').
	self deny: (shows value: 'Timer(Counter)>>fail')
]

{ #category : 'tests - proofs' }
BrkComparisonTest >> testExceptionIsShownByItsOwnMethod [

	| break |
	self onBoth: [ :builder |
			builder
				class: #CounterError superclass: #Error;
				class: #Counter;
				class: #Clock ].
	old method: 'fail ^ CounterError signal: ''full''' in: #Counter.
	new method: 'fail ^ NotFound signal: ''full''' in: #Counter.
	break := self breaks first.
	self assert: (break isShownBy: (self snippetFailingWith: 'NotFound: full' in: #( 'Counter>>fail' ))).
	self deny: (break isShownBy: (self snippetFailingWith: 'NotFound: full' in: #( 'Clock>>fail' )))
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

{ #category : 'tests - methods' }
BrkComparisonTest >> testMethodRemovedAboveAnAbstractOneIsAsked [
	"Pharo can still have a method of this name that only asks for one. So one question is not enough."

	| break |
	self onBoth: [ :builder | builder class: #CounterBag superclass: #Collection ].
	old method: 'do: aBlock aBlock value: 1' in: #CounterBag.
	break := self assertOneBreak: '`CounterBag>>#do:` is gone'.
	self assert: break questions size equals: 2.
	self assert: (break acceptsMessage: 'SubclassResponsibility: CounterBag had the subclass responsibility to implement #do:').
	self deny: (break acceptsMessage: 'SubclassResponsibility: CounterBag had the subclass responsibility to implement #add:').
	self deny: (break acceptsMessage: 'SubclassResponsibility: ClockBag had the subclass responsibility to implement #do:').
	self assert: (break explains: (BrkTestResult from: {
					  ('test' -> 'CounterBagTest>>#testDo').
					  ('outcome' -> 'error').
					  ('exception' -> 'SubclassResponsibility').
					  ('message' -> 'CounterBag had the subclass responsibility to implement #do:') } asDictionary))
]

{ #category : 'tests - methods' }
BrkComparisonTest >> testMethodRemovedExplainsAnObjectOfANewClass [
	"Clock is new too, and has nothing to do with Counter."

	| explains |
	self onBoth: [ :builder | builder class: #Counter ].
	old method: 'reset ^ 0' in: #Counter.
	new
		class: #SmallCounter superclass: #Counter;
		class: #Clock.
	explains := [ :className |
		            self breaks first explains: (BrkTestResult from: {
					             ('test' -> 'CounterTest>>#testReset').
					             ('outcome' -> 'error').
					             ('message' -> 'the message was not understood').
					             ('receiver' -> className).
					             ('selector' -> 'reset') } asDictionary) ].
	self assert: (explains value: 'SmallCounter').
	self deny: (explains value: 'Clock')
]

{ #category : 'tests - variables' }
BrkComparisonTest >> testPoolRemoved [

	old class: #Counter superclass: #Object with: [ :definition | definition poolDictionaryNames: #( ChronologyConstants ) ].
	new class: #Counter.
	self assertOneBreak: '`Counter` no longer has the pool `ChronologyConstants`'
]

{ #category : 'tests - methods' }
BrkComparisonTest >> testQuestionsAboutARemovedMethodRun [
	"The versions here have the names of classes of Pharo, so that the questions can run. A Bag answers isEmpty, and a Collection only asks for do:."

	| questions |
	self onBoth: [ :builder |
			builder
				class: #Bag;
				class: #Collection ].
	old
		method: 'isEmpty ^ true' in: #Bag;
		method: 'do: aBlock aBlock value: 1' in: #Collection.
	questions := self breaks collect: [ :each | each questions collect: [ :question | question code ] ] as: Array.
	self assert: (questions collect: [ :each | each size ]) equals: #( 2 2 ).
	questions first do: [ :each | self class compiler evaluate: each ].
	self class compiler evaluate: questions second first.
	self should: [ self class compiler evaluate: questions second last ] raise: AssertionFailure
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

{ #category : 'tests - methods' }
BrkComparisonTest >> testTestToolsAreCompared [
	"A user can call them, although the name of the package speaks of tests."

	self onBoth: [ :builder |
			builder
				package: 'Counter-Testing';
				class: #CounterProbe ].
	old method: 'verify ^ true' in: #CounterProbe.
	self assertOneBreak: '`CounterProbe>>#verify` is gone'
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitConflict [

	| break |
	self conflictWhenUsing: 'TCount' andNow: 'TCount + TClock'.
	break := self assertOneBreak: '`Counter>>#reset` now only signals an error, because the traits `TCount` and `TClock` each have a method of that name'.
	self assert: break kind equals: 'trait-conflict'.
	self assert:
		(break acceptsMessage: 'Error: A class or trait does not properly resolve a conflict between multiple traits it uses.').
	self deny: (break acceptsMessage: 'Error: The file is not there')
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitConflictBecauseATraitGetsAMethod [
	"The class did not change."

	self conflictWhenUsing: 'TCount + (TClock - {#reset})' andNow: 'TCount + (TClock - {#reset})'.
	self assertEmpty: self breaks.
	new method: 'count ^ 12' in: #TClock.
	self assertOneBreak:
		'`Counter>>#count` now only signals an error, because the traits `TCount` and `TClock` each have a method of that name'
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitConflictBecauseOfParentheses [
	"Pharo looks for no conflict when the whole composition leaves something out."

	self conflictWhenUsing: 'TCount + TClock - {#count}' andNow: 'TCount + (TClock - {#count})'.
	self assertOneBreak:
		'`Counter>>#reset` now only signals an error, because the traits `TCount` and `TClock` each have a method of that name'
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitConflictExplainsAFailedTest [

	| break result |
	self conflictWhenUsing: 'TCount' andNow: 'TCount + TClock'.
	break := self breaks first.
	result := [ :stack |
		          BrkTestResult from: {
				          ('test' -> 'CounterTest>>#testReset').
				          ('outcome' -> 'error').
				          ('exception' -> 'Error').
				          ('message' -> 'A class or trait does not properly resolve a conflict between multiple traits it uses.').
				          ('stack' -> stack) } asDictionary ].
	self assert: (break explains: (result value: #( 'Counter(Object)>>#traitConflict' 'Counter>>#reset' ))).
	self deny: (break explains: (result value: #( 'Counter>>#count' ))).
	self deny: (break explains: (result value: #( 'Clock>>#reset' ))).
	self deny: (break explains: (result value: #( 'Counter class>>#reset' )))
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitConflictInPlaceOfAWrittenMethod [

	self conflictWhenUsing: 'TCount + TClock' andNow: 'TCount + TClock'.
	old method: 'reset ^ 5' in: #Counter.
	self assertOneBreak: '`Counter>>#reset` now only signals an error, because the traits `TCount` and `TClock` each have a method of that name'
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitConflictInsideATraitIsSaidOnce [
	"The class uses the trait in both versions, so it is not named again."

	self onBoth: [ :builder |
			builder
				trait: #TCount;
				method: 'reset ^ 0' in: #TCount;
				trait: #TClock;
				method: 'reset ^ 12' in: #TClock ].
	old trait: #TBoth uses: 'TCount'.
	new trait: #TBoth uses: 'TCount + TClock'.
	self onBoth: [ :builder | builder class: #Counter superclass: #Object traits: 'TBoth' ].
	self assertOneBreak: '`TBoth>>#reset` now only signals an error, because the traits `TCount` and `TClock` each have a method of that name'
]

{ #category : 'tests - proofs' }
BrkComparisonTest >> testTraitConflictInsideATraitIsShownByAUser [
	"A trait has no objects. The class that uses it runs its method."

	| break |
	self onBoth: [ :builder |
			builder
				trait: #TCount;
				method: 'reset ^ 0' in: #TCount;
				trait: #TClock;
				method: 'reset ^ 12' in: #TClock ].
	old trait: #TBoth uses: 'TCount'.
	new trait: #TBoth uses: 'TCount + TClock'.
	self onBoth: [ :builder |
			builder
				class: #Counter superclass: #Object traits: 'TBoth';
				class: #Clock ].
	break := self breaks first.
	self assert:
		(break isShownBy: (self snippetFailingWith: 'Error: resolve a conflict between multiple traits' in: #( 'Counter>>reset' ))).
	self deny:
		(break isShownBy: (self snippetFailingWith: 'Error: resolve a conflict between multiple traits' in: #( 'Clock>>reset' )))
]

{ #category : 'tests - proofs' }
BrkComparisonTest >> testTraitConflictIsShownByItsOwnClass [
	"The error names no class, and Clock gets the same one. SmallCounter inherits the method of Counter, and OwnCounter gets a conflict of its own."

	| shows message |
	self conflictWhenUsing: 'TCount' andNow: 'TCount + TClock'.
	self onBoth: [ :builder | builder class: #SmallCounter superclass: #Counter ].
	self onBoth: [ :builder |
			builder
				trait: #TOther;
				method: 'reset ^ 13' in: #TOther ].
	old class: #Clock superclass: #Object traits: 'TClock'.
	new class: #Clock superclass: #Object traits: 'TClock + TOther'.
	old class: #OwnCounter superclass: #Counter traits: 'TClock'.
	new class: #OwnCounter superclass: #Counter traits: 'TClock + TOther'.
	message := 'Error: A class or trait does not properly resolve a conflict between multiple traits it uses.'.
	shows := [ :subject :calls |
	         (self breaks detect: [ :each | each subject = subject ]) isShownBy: (self snippetFailingWith: message in: calls) ].
	self assert: (shows value: 'Counter>>#reset' value: #( 'Counter(Object)>>traitConflict' 'Counter>>reset' )).
	self assert: (shows value: 'Counter>>#reset' value: #( 'SmallCounter(Counter)>>reset' 'UndefinedObject>>DoIt' )).
	self assert: (shows value: 'Clock>>#reset' value: #( 'Clock>>reset' )).
	self deny: (shows value: 'Counter>>#reset' value: #( 'Clock(Object)>>traitConflict' 'Clock>>reset' )).
	self deny: (shows value: 'Counter>>#reset' value: #( 'OwnCounter>>reset' )).
	self deny: (shows value: 'Counter>>#reset' value: #( 'Counter>>count' )).
	self deny: (shows value: 'Counter>>#reset' value: #( 'Counter class>>reset' ))
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitConflictOnTheClassSide [

	self onBoth: [ :builder |
			builder
				trait: #TCount;
				classMethod: 'zero ^ 0' in: #TCount;
				trait: #TClock;
				classMethod: 'zero ^ 12' in: #TClock ].
	old class: #Counter superclass: #Object traits: 'TCount'.
	new class: #Counter superclass: #Object traits: 'TCount + TClock'.
	self assertOneBreak: '`Counter class>>#zero` now only signals an error, because the traits `TCount` and `TClock` each have a method of that name'
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitConflictResolvedByAMethodIsNoBreak [

	self conflictWhenUsing: 'TCount' andNow: 'TCount + TClock'.
	new method: 'reset ^ 5' in: #Counter.
	self assertEmpty: self breaks
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitConflictResolvedIsNoBreak [

	#( 'TCount + (TClock - {#reset})' '(TCount + TClock) withPrecedenceOf: TClock' '(TCount - {#reset}) + TClock' ) do: [ :each |
			self setUp.
			self conflictWhenUsing: 'TCount' andNow: each.
			self assertEmpty: self breaks ]
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitConflictThatCameWithATrait [
	"The trait had the conflict already, but the class did not use it."

	self onBoth: [ :builder |
			builder
				trait: #TCount;
				method: 'reset ^ 0' in: #TCount;
				trait: #TClock;
				method: 'reset ^ 12' in: #TClock;
				trait: #TBoth uses: 'TCount + TClock' ].
	old class: #Counter superclass: #Object traits: 'TCount'.
	new class: #Counter superclass: #Object traits: 'TBoth'.
	self assertOneBreak: '`Counter>>#reset` now only signals an error, because the traits `TCount` and `TClock` each have a method of that name'
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitConflictThereBeforeIsNoBreak [

	self conflictWhenUsing: 'TCount + TClock' andNow: 'TClock + TCount'.
	self assertEmpty: self breaks
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitConflictWithAMethodBehindASecondName [
	"The class gets `reset` from `count`. Pharo still sees that TClock has a `reset` of its own."

	self conflictWhenUsing: 'TCount' andNow: 'TCount + (TClock @ {#reset->#time})'.
	self assertOneBreak:
		'`Counter>>#reset` now only signals an error, because the traits `TCount` and `TClock` each have a method of that name'
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitConflictWithAMethodOfACollection [
	"Each collection has size. For do:, Collection only says that a subclass must write it."

	self onBoth: [ :builder |
			builder
				trait: #TCount;
				method: 'size ^ 3' in: #TCount;
				method: 'do: aBlock ^ 3' in: #TCount;
				trait: #TClock;
				method: 'size ^ 4' in: #TClock;
				method: 'do: aBlock ^ 4' in: #TClock ].
	old class: #Heap superclass: #Collection.
	new class: #Heap superclass: #Collection traits: 'TCount + TClock'.
	self assertOneBreak:
		'`Heap>>#size` now only signals an error, because the traits `TCount` and `TClock` each have a method of that name'
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitConflictWithAMethodOfPharo [
	"Every object has printOn:, and no file of the project says so. No object has reset."

	self onBoth: [ :builder |
			builder
				trait: #TCount;
				method: 'printOn: aStream ^ 3' in: #TCount;
				method: 'reset ^ 0' in: #TCount;
				trait: #TClock;
				method: 'printOn: aStream ^ 4' in: #TClock;
				method: 'reset ^ 12' in: #TClock ].
	old class: #Counter.
	new class: #Counter superclass: #Object traits: 'TCount + TClock'.
	self assertOneBreak: '`Counter>>#printOn:` now only signals an error, because the traits `TCount` and `TClock` each have a method of that name'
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

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitLostWithoutAMethodThatWasLeftOut [

	| break |
	self usersOfTrait: 'TCount - {#count}' andNow: nil.
	break := self assertOneBreak: '`Counter` no longer inherits from `TCount`, and loses 1 of its methods'.
	self assert: (break lostMethods collect: [ :each | each selector ] as: Array) equals: #( reset )
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitMethodLeftOut [

	self usersOfTrait: 'TCount' andNow: 'TCount - {#count}'.
	self assertOneBreak: '`Counter>>#count` is gone'
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitMethodLeftOutAndWrittenIsNoBreak [

	self usersOfTrait: 'TCount' andNow: 'TCount - {#count}'.
	new method: 'count ^ 8' in: #Counter.
	self assertEmpty: self breaks
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitMethodLeftOutForAnAbstractOne [

	self usersOfTrait: 'TCount' andNow: 'TCount - {#count}'.
	new method: 'count ^ self subclassResponsibility' in: #Counter.
	self assertOneBreak: 'Each subclass must now write the method `Counter>>#count`, which had code'
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitMethodLosesItsSecondName [

	self usersOfTrait: 'TCount @ {#size->#count}' andNow: 'TCount'.
	self assertOneBreak: '`Counter>>#size` is gone'
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitMethodNeverThereIsNoBreak [

	self usersOfTrait: 'TCount - {#count}' andNow: 'TCount - #count'.
	self assertEmpty: self breaks
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitMethodOfClassSideLeftOut [

	| composition |
	composition := [ :aString |
		               [ :definition |
			               definition
				               traitComposition: 'TCount';
				               classTraitComposition: aString ] ].
	self onBoth: [ :builder |
			builder
				trait: #TCount;
				classMethod: 'zero ^ 0' in: #TCount ].
	old class: #Counter superclass: #Object with: (composition value: 'TCount classTrait').
	new class: #Counter superclass: #Object with: (composition value: 'TCount classTrait - {#zero}').
	self assertOneBreak: '`Counter class>>#zero` is gone'
]

{ #category : 'tests - traits' }
BrkComparisonTest >> testTraitMethodRemovedIsSaidOnce [
	"The trait lost it, so the class is not named again."

	self usersOfTrait: 'TCount @ {#size->#count}' andNow: 'TCount'.
	old method: 'step ^ 1' in: #TCount.
	self assert: (self breaks collect: [ :each | each subject ] as: Set) equals: #( 'TCount>>#step' 'Counter>>#size' ) asSet
]

{ #category : 'tests - classes' }
BrkComparisonTest >> testTraitTurnedIntoClass [

	old trait: #TCount.
	new class: #TCount.
	self assertOneBreak: 'The trait `TCount` is now a class'
]

{ #category : 'private' }
BrkComparisonTest >> usersOfTrait: aComposition andNow: anotherComposition [
	"A trait that both versions have, and a class that uses it in two ways."

	self onBoth: [ :builder |
			builder
				trait: #TCount;
				method: 'count ^ 3 + 4' in: #TCount;
				method: 'reset ^ 0' in: #TCount ].
	old class: #Counter superclass: #Object traits: aComposition.
	new class: #Counter superclass: #Object traits: anotherComposition
]
