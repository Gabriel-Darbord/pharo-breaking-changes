"
I test what is public, and the reason that the report gives.
"
Class {
	#name : 'BrkVisibilityRulesTest',
	#superclass : 'TestCase',
	#instVars : [
		'builder'
	],
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'private' }
BrkVisibilityRulesTest >> isPublic: aSelector with: associations [

	^ ((self rulesWith: associations) visibilityOfMethod:
		   ((builder version classNamed: #Counter) localMethod: aSelector classSide: false)) isPublic
]

{ #category : 'private' }
BrkVisibilityRulesTest >> rulesWith: associations [

	^ BrkVisibilityRules version: builder version settings: (BrkSettings from: associations asDictionary)
]

{ #category : 'running' }
BrkVisibilityRulesTest >> setUp [

	super setUp.
	builder := BrkVersionBuilder new.
	builder class: #Counter superclass: #Object slots: #( count )
]

{ #category : 'tests' }
BrkVisibilityRulesTest >> testClassSlotUsedByAClassSideIsPublic [
	"The instance side of a subclass cannot see it."

	| class |
	builder
		class: #Counter superclass: #Object with: [ :definition | definition classInstVarNames: #( current last ) ];
		class: #BigCounter superclass: #Counter;
		classMethod: 'reset current := nil' in: #BigCounter;
		method: 'forget last := nil' in: #BigCounter.
	class := builder version classNamed: #Counter.
	self assert: ((self rulesWith: #(  )) visibilityOfClassSlot: #current in: class) isPublic.
	self deny: ((self rulesWith: #(  )) visibilityOfClassSlot: #last in: class) isPublic
]

{ #category : 'tests' }
BrkVisibilityRulesTest >> testExamplesAreInternal [

	builder
		package: 'Counter-Examples';
		class: #CounterDemo.
	self deny: ((self rulesWith: #(  )) visibilityOfClass: (builder version classNamed: #CounterDemo)) isPublic
]

{ #category : 'tests' }
BrkVisibilityRulesTest >> testInitializationIsInternal [

	builder method: 'initializeOn: aNumber count := aNumber' in: #Counter.
	self deny: (self isPublic: #initializeOn: with: #(  ))
]

{ #category : 'tests' }
BrkVisibilityRulesTest >> testMethodInNoPrivateProtocolIsPublic [

	builder method: 'add ^ 1' in: #Counter.
	self assert: (self isPublic: #add with: #(  ))
]

{ #category : 'tests' }
BrkVisibilityRulesTest >> testMethodInPrivateProtocolIsInternal [

	builder method: 'add ^ 1' in: #Counter protocol: 'private - adding'.
	self deny: (self isPublic: #add with: #(  ))
]

{ #category : 'tests' }
BrkVisibilityRulesTest >> testPageOfTheInspectorIsInternal [

	builder method: 'pageOn: aBuilder <inspectorPresentationOrder: 1 title: ''Count''> ^ aBuilder newLabel' in: #Counter.
	self deny: (self isPublic: #pageOn: with: #(  ))
]

{ #category : 'tests' }
BrkVisibilityRulesTest >> testPoolThatASubclassUsesIsPublic [

	builder
		class: #Limits superclass: #SharedPool with: [ :definition | definition classVarNames: #( Highest ) ];
		class: #Record superclass: #Object with: [ :definition | definition poolDictionaryNames: #( Limits ) ];
		class: #BigRecord superclass: #Record;
		method: 'highest ^ Highest' in: #BigRecord.
	self assert: ((self rulesWith: #(  )) visibilityOfVariable: #Limits in: (builder version classNamed: #Record)) isPublic
]

{ #category : 'tests' }
BrkVisibilityRulesTest >> testPrivateMethodThatATestUsesIsPublic [

	builder
		method: 'addSome ^ 1' in: #Counter protocol: 'private';
		package: 'Counter-Tests';
		class: #CounterTest superclass: #TestCase;
		method: 'testAdd self assert: Counter new addSome equals: 1' in: #CounterTest.
	self assert: (self isPublic: #addSome with: #(  ))
]

{ #category : 'tests' }
BrkVisibilityRulesTest >> testSettingsDecideFirst [

	builder method: 'add ^ 1' in: #Counter.
	self deny: (self isPublic: #add with: { ('internal' -> #( 'Counter>>#add' )) }).
	self assert: (self isPublic: #add with: {
				 ('internal' -> #( 'Counter*' )).
				 ('public' -> #( 'Counter>>#add' )) })
]

{ #category : 'tests' }
BrkVisibilityRulesTest >> testSlotIsInternalWithoutUser [

	self deny: ((self rulesWith: #(  )) visibilityOfVariable: #count in: (builder version classNamed: #Counter)) isPublic
]

{ #category : 'tests' }
BrkVisibilityRulesTest >> testSlotThatASubclassUsesIsPublic [

	builder
		class: #BigCounter superclass: #Counter;
		method: 'grow count := count * 2' in: #BigCounter.
	self assert: ((self rulesWith: #(  )) visibilityOfVariable: #count in: (builder version classNamed: #Counter)) isPublic
]
