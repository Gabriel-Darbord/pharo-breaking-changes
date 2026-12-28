"
I resolve a project with the new version selection of Metacello, and find what repairs it.

An error stops the resolver only at the dependency that has it, but what that dependency needs then stays unknown. So I choose a repair for each error, do as if it was made, and resolve again, until there is no error, or no repair that I can choose. The resolver is the one of Pharo, `MetacelloMaxVSResolver`. I decide no version.

	(BrkRepairedResolution root: 'github://moosetechnology/Moose:v13.0.0' project: 'Moose' source: source)
		run;
		faults
"
Class {
	#name : 'BrkRepairedResolution',
	#superclass : 'Object',
	#instVars : [
		'root',
		'project',
		'groups',
		'source',
		'resolution',
		'faults',
		'first',
		'left',
		'tried'
	],
	#category : 'BreakingChanges-Resolver',
	#package : 'BreakingChanges-Resolver'
}

{ #category : 'testing' }
BrkRepairedResolution class >> isPossible [
	"Whether this Pharo has the new version selection."

	^ self environment includesKey: #MetacelloMaxVSResolver
]

{ #category : 'instance creation' }
BrkRepairedResolution class >> root: aDescription project: aProjectName source: aRepairedSource [

	^ self new setRoot: aDescription project: aProjectName source: aRepairedSource
]

{ #category : 'accessing' }
BrkRepairedResolution >> faults [
	"In the order that I found them: what lies deeper comes later."

	^ faults
]

{ #category : 'converting' }
BrkRepairedResolution >> faultsAsJSON [
	"A version that I only planned does not exist. What its baseline must change is for the first version of the repository."

	| planned |
	planned := self repairs select: [ :each | each version isNil ] thenCollect: [ :each | each repository ].
	^ faults
		  collect: [ :fault |
			  | json |
			  json := fault asJSON.
			  json at: 'left' put: (left includes: fault).
			  (json at: 'repairs') do: [ :each | (planned includes: (each at: 'repository')) ifTrue: [ each at: 'version' put: nil ] ].
			  json ]
		  as: Array
]

{ #category : 'accessing' }
BrkRepairedResolution >> groups: aCollection [
	"The groups of the root to resolve. Without a name, its default one."

	groups := aCollection
]

{ #category : 'private' }
BrkRepairedResolution >> keepWhatIsNeeded [
	"A round can meet a version that the other repairs then replace. Its faults ask nothing of anybody. I look only at what the last round read, which has no error: an error would hide what is behind it."

	faults do: [ :fault | fault keepRepairs: [ :each | each canBeTried and: [ each changesAnyOf: source baselinesRead ] ] ].
	faults := faults reject: [ :each | each repairs isEmpty ]
]

{ #category : 'private' }
BrkRepairedResolution >> learn: someFaults [
	"Answer whether there is something new to try. A repair that I already tried did not help."

	| isNew |
	isNew := false.
	someFaults do: [ :each |
		| known |
		known := faults detect: [ :other | other key = each key ] ifNone: [
			         isNew := isNew or: [ each repairs anySatisfy: [ :repair | repair canBeTried ] ].
			         faults add: each ].
		each repairs copy do: [ :repair | isNew := (known repair: repair) or: [ isNew ] ] ].
	^ isNew
]

{ #category : 'accessing' }
BrkRepairedResolution >> left [
	"The faults that no repair took away."

	^ left
]

{ #category : 'accessing' }
BrkRepairedResolution >> limit [
	"The longest chain of projects that need each other is much shorter."

	^ 40
]

{ #category : 'accessing' }
BrkRepairedResolution >> needs [
	"The repositories of the projects that a load would take."

	| rootRepository |
	rootRepository := (source nameIn: root) ifNil: [ '' ].
	^ ((resolution buildList values collect: [ :each | each repository ]) reject: [ :each |
		   each asLowercase endsWith: '/' , rootRepository asLowercase ]) asSet asArray sorted
]

{ #category : 'accessing' }
BrkRepairedResolution >> repairs [
	"Several faults can have the same one."

	| repairs |
	repairs := OrderedCollection new.
	faults do: [ :fault |
		fault repairs do: [ :each | (each canBeTried and: [ (repairs includes: each) not ]) ifTrue: [ repairs add: each ] ] ].
	^ repairs
]

{ #category : 'accessing' }
BrkRepairedResolution >> resolution [
	"The last one, with all the repairs."

	^ resolution
]

{ #category : 'private' }
BrkRepairedResolution >> resolve [
	"A resolver can work only once. It starts without the projects that this Pharo already has: which ones they are says nothing about the project."

	| environment |
	environment := self class environment.
	source repairs: self repairs.
	tried addAll: self repairs.
	resolution := ((environment at: #MetacelloMaxVSResolver) source: source)
		              registry: (environment at: #MetacelloProjectRegistry) new;
		              resolve: root project: project loads: groups.
	first ifNil: [ first := resolution ]
]

{ #category : 'testing' }
BrkRepairedResolution >> resolves [
	"Whether the project is ready as it is published."

	^ first hasErrors not
]

{ #category : 'testing' }
BrkRepairedResolution >> resolvesOnceRepaired [

	^ resolution hasErrors not
]

{ #category : 'running' }
BrkRepairedResolution >> run [

	| found rounds |
	rounds := 0.
	[
		self resolve.
		found := (BrkRepairFinder for: resolution source: source repairs: self tried) faults.
		rounds := rounds + 1.
		(self learn: found) and: [ rounds < self limit ] ] whileTrue.
	left := faults select: [ :each | found anySatisfy: [ :other | other key = each key ] ].
	self resolvesOnceRepaired ifTrue: [ self keepWhatIsNeeded ]
]

{ #category : 'initialization' }
BrkRepairedResolution >> setRoot: aDescription project: aProjectName source: aRepairedSource [

	root := aDescription.
	project := aProjectName.
	source := aRepairedSource.
	groups := #(  ).
	faults := OrderedCollection new.
	tried := Set new.
	left := #(  )
]

{ #category : 'accessing' }
BrkRepairedResolution >> tried [
	"All the repairs of the rounds before, also those that did not help."

	^ tried
]
