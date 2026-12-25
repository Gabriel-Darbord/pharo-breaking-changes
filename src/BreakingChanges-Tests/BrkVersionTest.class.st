"
I test the model of the code of one version: classes, traits, methods and what they inherit.
"
Class {
	#name : 'BrkVersionTest',
	#superclass : 'TestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'tests' }
BrkVersionTest >> testClassReadsItsDefinition [

	| class |
	class := (BrkVersionBuilder new
		          class: #Base superclass: #Object slots: #( size );
		          class: #Counter superclass: #Base with: [ :definition |
				          definition
					          instVarNames: #( count );
					          classVarNames: #( Current );
					          poolDictionaryNames: #( ChronologyConstants );
					          traitComposition: 'TCount + (TReset - {#reset})' ];
		          version) classNamed: #Counter.
	self assertCollection: class allSlots hasSameElements: #( count size ).
	self assert: class classVariables asArray equals: #( Current ).
	self assert: class pools asArray equals: #( ChronologyConstants ).
	self assert: class traits asArray equals: #( TCount TReset ).
	self assert: (class inheritsFrom: #Object)
]

{ #category : 'tests' }
BrkVersionTest >> testExtensionDoesNotDefineTheClass [

	| version |
	version := BrkVersionBuilder new
		           method: 'asCounter ^ 3' in: #Integer protocol: '*Counter';
		           version.
	self assertEmpty: version classes.
	self assert: version extendedClasses size equals: 1.
	self assert: (version definedClassNamed: #Integer) isNil
]

{ #category : 'tests' }
BrkVersionTest >> testLookupGoesUpAndThroughTraits [

	| class |
	class := (BrkVersionBuilder new
		          trait: #TCount;
		          method: 'count ^ 3' in: #TCount;
		          class: #Base superclass: #Object traits: 'TCount';
		          method: 'size ^ 4' in: #Base;
		          class: #Counter superclass: #Base;
		          version) classNamed: #Counter.
	self assert: (class lookup: #size classSide: false) className equals: #Base.
	self assert: (class lookup: #count classSide: false) className equals: #TCount.
	self assert: (class lookup: #size classSide: true) isNil
]

{ #category : 'tests' }
BrkVersionTest >> testTestClassOfAnotherProject [
	"The version does not hold the superclass."

	| version |
	version := BrkVersionBuilder new
		           class: #WebCheck superclass: #OtherProjectTestCase;
		           class: #ImageCheck superclass: #ClassTestCase;
		           class: #SmallCheck superclass: #WebCheck;
		           class: #Counter superclass: #Model;
		           class: #Latest superclass: #OtherProjectModel;
		           version.
	#( WebCheck ImageCheck SmallCheck ) do: [ :each | self assert: (version classNamed: each) isTestClass ].
	#( Counter Latest ) do: [ :each | self deny: (version classNamed: each) isTestClass ]
]

{ #category : 'tests' }
BrkVersionTest >> testTestPackage [

	self assert: (BrkVersion new isTestPackage: 'Counter-Tests-Core').
	self assert: (BrkVersion new isTestPackage: 'Counter-Test').
	self deny: (BrkVersion new isTestPackage: 'Counter-Core').
	self deny: (BrkVersion new isTestPackage: 'LatestNews')
]
