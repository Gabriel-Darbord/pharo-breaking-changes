"
I compare rules that say which methods of a project are public, with what other projects really call.

I read a folder that holds many projects, each in a folder of its own. A project uses another one when it names one of its classes. The methods that it then calls, and that neither Pharo nor a third project has, are public without a doubt: somebody uses them. A good rule calls all of these public, and few of the others.

	(BrkVisibilityStudy in: 'projects' asFileReference) report
"
Class {
	#name : 'BrkVisibilityStudy',
	#superclass : 'Object',
	#instVars : [
		'versions',
		'ownSelectors',
		'sentSelectors',
		'namedClasses',
		'pharoSelectors',
		'guesses'
	],
	#category : 'BreakingChanges-Evaluation',
	#package : 'BreakingChanges-Evaluation'
}

{ #category : 'instance creation' }
BrkVisibilityStudy class >> in: aFileReference [

	^ self new readProjectsIn: aFileReference
]

{ #category : 'initialization' }
BrkVisibilityStudy >> addVersion: aVersion named: aName [

	| sent named |
	versions at: aName put: aVersion.
	ownSelectors at: aName put: (aVersion methods collect: [ :each | each selector ] as: Set).
	sent := Set new.
	named := Set new.
	aVersion methods do: [ :each |
			sent addAll: each sends.
			named addAll: each references ].
	aVersion classes do: [ :each | each superclassName ifNotNil: [ :name | named add: name ] ].
	sentSelectors at: aName put: sent.
	namedClasses at: aName put: named
]

{ #category : 'rules' }
BrkVisibilityStudy >> isHidden: aMethod [
	"What the rules of the tool say, without the uses."

	^ (self isInPublicProtocol: aMethod) not or: [ aMethod isExample or: [ aMethod isForTools or: [ aMethod isInitialization ] ] ]
]

{ #category : 'rules' }
BrkVisibilityStudy >> isInPublicProtocol: aMethod [

	^ (aMethod protocol includesSubstring: 'private' caseSensitive: false) not
]

{ #category : 'rules' }
BrkVisibilityStudy >> methodsOf: aName [
	"The methods that a user could call: no tests, no baselines."

	| version |
	version := versions at: aName.
	^ version methods reject: [ :each |
			  (version isTestPackage: each packageName) or: [
				  (each className beginsWith: 'BaselineOf') or: [ (version classNamed: each className) isTestClass ] ] ]
]

{ #category : 'uses' }
BrkVisibilityStudy >> ownClassNamesOf: aName [
	"The classes that no other project defines, nor Pharo."

	^ ((versions at: aName) classes collect: [ :each | each name ] as: Set) select: [ :each |
			  (self class environment includesKey: each) not and: [
				  versions keys allSatisfy: [ :other | other = aName or: [ ((versions at: other) definedClassNamed: each) isNil ] ] ] ]
]

{ #category : 'initialization' }
BrkVisibilityStudy >> readProjectsIn: aFileReference [

	versions := Dictionary new.
	ownSelectors := Dictionary new.
	sentSelectors := Dictionary new.
	namedClasses := Dictionary new.
	guesses := Dictionary new.
	pharoSelectors := self selectorsOfPharo.
	aFileReference directories do: [ :each |
			[ self addVersion: (BrkVersionReader readFolder: each) named: each basename ]
				on: BrkError
				do: [ :error | error messageText traceCr ] ]
]

{ #category : 'report' }
BrkVisibilityStudy >> rowOf: aName [
	"For each rule, the part of the methods that it calls public, and the part of the really used ones among them. Nil when nobody uses the project."

	| users used methods shown rules |
	users := self usersOfCached: aName.
	used := users collect: [ :each | self selectorsOf: aName usedBy: each ].
	(used allSatisfy: [ :each | each isEmpty ]) ifTrue: [ ^ nil ].
	methods := self methodsOf: aName.
	shown := self selectorsShownBy: aName.
	rules := {
		         [ :method :user | self isInPublicProtocol: method ].
		         [ :method :user | shown includes: method selector ].
		         [ :method :user |
		         (1 to: users size) anySatisfy: [ :index | index ~= user and: [ (used at: index) includes: method selector ] ] ].
		         [ :method :user | (self isInPublicProtocol: method) or: [ shown includes: method selector ] ].
		         [ :method :user | (self isHidden: method) not or: [ shown includes: method selector ] ] }.
	^ {
		  aName.
		  users size.
		  methods size } , (rules collect: [ :each | self scoreOf: each for: methods used: used ])
]

{ #category : 'report' }
BrkVisibilityStudy >> rows [

	^ versions keys sorted collect: [ :each | self rowOf: each ] thenReject: [ :each | each isNil ]
]

{ #category : 'report' }
BrkVisibilityStudy >> scoreOf: aRule for: methods used: usedByUser [
	"How many methods are public, how many really used ones there are, and how many of these are public. The rule may look at the other users only, so I ask once for each user."

	| public total found |
	public := methods count: [ :each | aRule value: each value: 0 ].
	total := 0.
	found := 0.
	usedByUser withIndexDo: [ :selectors :index |
			methods select: [ :each | selectors includes: each selector ] thenDo: [ :each |
					total := total + 1.
					(aRule value: each value: index) ifTrue: [ found := found + 1 ] ] ].
	^ {
		  public.
		  total.
		  found }
]

{ #category : 'uses' }
BrkVisibilityStudy >> selectorsOf: aName usedBy: aUserName [
	"Those that only this project can answer to."

	| others |
	others := (versions keys copyWithoutAll: {
			           aName.
			           aUserName }) select: [ :each | (self usersOfCached: each) includes: aUserName ].
	^ (sentSelectors at: aUserName) select: [ :each |
			  ((ownSelectors at: aName) includes: each) and: [
					  (pharoSelectors includes: each) not and: [
						  ((ownSelectors at: aUserName) includes: each) not and: [
							  others noneSatisfy: [ :other | (ownSelectors at: other) includes: each ] ] ] ] ]
]

{ #category : 'private' }
BrkVisibilityStudy >> selectorsOfPharo [
	"Without this project, which can be in the image."

	| selectors |
	selectors := Set new.
	self class environment allClassesAndTraits do: [ :each |
			(each name beginsWith: 'Brk') ifFalse: [
					selectors
						addAll: each selectors;
						addAll: each classSide selectors ] ].
	^ selectors
]

{ #category : 'rules' }
BrkVisibilityStudy >> selectorsShownBy: aName [
	"What the tests, the examples, the class comments and the documentation of the project send."

	| finder |
	finder := BrkSnippetFinder on: (versions at: aName).
	^ finder usedSelectors
]

{ #category : 'uses' }
BrkVisibilityStudy >> slotsUsedOutside [
	"The variables of a class that a subclass in another project names, as class -> names. Empty names say that the subclass uses only methods."

	^ self subclassesOutside collect: [ :each |
			  | names |
			  names := Set new.
			  each value methods do: [ :method | method ast nodesDo: [ :node | node isVariable ifTrue: [ names add: node name asString ] ] ].
			  each key -> ((each key allSlots collect: [ :slot | slot asString ]) select: [ :slot | names includes: slot ]) asSet ]
]

{ #category : 'uses' }
BrkVisibilityStudy >> subclassesOutside [
	"Associations of a class and a class of another project that inherits from it."

	| found |
	found := OrderedCollection new.
	versions keys sorted do: [ :each |
			| own |
			own := self ownClassNamesOf: each.
			versions keysAndValuesDo: [ :other :version |
					other = each ifFalse: [
							version classes do: [ :class |
									((own includes: class superclassName) and: [ (version isTestPackage: class packageName) not ]) ifTrue: [
										found add: ((versions at: each) definedClassNamed: class superclassName) -> class ] ] ] ] ].
	^ found
]

{ #category : 'uses' }
BrkVisibilityStudy >> usersOf: aName [
	"The projects that name a class of this one, one that they do not define themselves."

	| classes |
	classes := self ownClassNamesOf: aName.
	^ versions keys sorted select: [ :each |
			  each ~= aName and: [
					  (namedClasses at: each) anySatisfy: [ :name |
						  (classes includes: name) and: [ ((versions at: each) definedClassNamed: name) isNil ] ] ] ]
]

{ #category : 'private' }
BrkVisibilityStudy >> usersOfCached: aName [

	^ guesses at: aName ifAbsentPut: [ self usersOf: aName ]
]

{ #category : 'accessing' }
BrkVisibilityStudy >> versions [

	^ versions
]
