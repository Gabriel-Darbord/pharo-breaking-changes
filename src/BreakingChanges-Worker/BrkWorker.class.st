"
I work in an image that holds one version of the compared project. The tool starts that image, loads my package in it, gives me one job, and never saves it. I must therefore depend on nothing else of the tool, and run in each Pharo version that a project supports.

A job is a JSON file. Its `job` is one of my selectors, its `output` is the file for the answer. I write the answer as lines of JSON, so that what I already found is not lost when the image crashes.

	BrkWorker run: 'job.json'
"
Class {
	#name : 'BrkWorker',
	#superclass : 'Object',
	#instVars : [
		'job',
		'output'
	],
	#category : 'BreakingChanges-Worker',
	#package : 'BreakingChanges-Worker'
}

{ #category : 'running' }
BrkWorker class >> run: aFileName [

	| job |
	job := aFileName asFileReference readStreamDo: [ :stream | STONJSON fromStream: stream ].
	^ self new runJob: job
]

{ #category : 'running' }
BrkWorker >> answer: associations [
	"Two parts can hold the same object, which JSON writes twice."

	((STON writer on: output)
		 jsonMode: true;
		 yourself)
		referencePolicy: #ignore;
		nextPut: associations asOrderedDictionary.
	output lf.
	output flush
]

{ #category : 'jobs' }
BrkWorker >> ask [
	"Say for each question whether the image answers it without an error."

	self closeNetwork.
	(job at: 'questions') do: [ :each | self answer: { ('error' -> (self errorOf: each)) } ]
]

{ #category : 'private' }
BrkWorker >> closeNetwork [
	"A proof that asks a server is true only as long as the server answers. This image is never saved."

	#( 'newTCP:' 'newUDP:' ) do: [ :each |
			Socket class compile: each , ' family
	^ Error signal: ''A proof uses no network''' ]
]

{ #category : 'jobs' }
BrkWorker >> contentsOfGroupsIn: aMetacelloVersion [

	| contents |
	contents := OrderedDictionary new.
	aMetacelloVersion groups do: [ :each | contents at: each name asString put: (self packagesFor: each name in: aMetacelloVersion) ].
	^ contents
]

{ #category : 'jobs' }
BrkWorker >> describe [
	"What the baseline says once it is loaded, and the names of the packages that came with it."

	| version |
	version := (self class environment at: (job at: 'baseline') asSymbol) version.
	self answer: { ('groups' -> (version groups collect: [ :each | each name asString ] as: Array)) }.
	self answer: { ('packages' -> (version packages collect: [ :each | each name asString ] as: Array)) }.
	self answer: { ('loaded' -> self loadedPackageNames) }.
	self answer: { ('contents' -> (self contentsOfGroupsIn: version)) }.
	self answer: { ('dependencies' -> (version projects collect: [ :each | self describeDependency: each in: version ] as: Array)) }
]

{ #category : 'private' }
BrkWorker >> describeDependency: aProjectSpec in: aMetacelloVersion [

	| className |
	className := [ aProjectSpec className asString ]
		             on: Error
		             do: [ :error | aProjectSpec name asString ].
	^ OrderedDictionary new
		  at: 'name' put: aProjectSpec name asString;
		  at: 'project' put: className;
		  at: 'repository'
		  put:
			  ([
			   (aProjectSpec repositoryDescriptions ifNil: [ '' ] ifNotNil: [ :descriptions | descriptions at: 1 ifAbsent: [ '' ] ])
				   asString ]
				   on: Error
				   do: [ :error | '' ]);
		  at: 'packages' put: (self packagesOfProject: className);
		  at: 'brings' put: (self packagesBroughtBy: className);
		  at: 'neededBy' put: (self packagesThatNeed: aProjectSpec name asString in: aMetacelloVersion);
		  yourself
]

{ #category : 'private' }
BrkWorker >> errorOf: aQuestion [
	"Nil when there is none."

	^ [
		  [
			  self class compiler evaluate: aQuestion.
			  nil ] valueWithin: 5 seconds onTimeout: [ 'It did not end in time' ] ]
		  on: Error
		  do: [ :error |
				  error return: ([ error description asString ]
						   on: Error
						   do: [ :another | error class name asString ]) ]
]

{ #category : 'jobs' }
BrkWorker >> export [
	"Write the loaded packages as Tonel files. The code of a dependency is only here."

	| folder |
	folder := (job at: 'folder') asFileReference ensureCreateDirectory.
	(job at: 'packages') do: [ :each |
			| version |
			version := MCVersion new
				           setPackage: (MCPackage named: each)
				           info: nil
				           snapshot: (MCPackage named: each) snapshot
				           dependencies: #(  ).
			TonelWriter fileOut: version on: folder ]
]

{ #category : 'private' }
BrkWorker >> load: aPackageName with: aBlock [
	"A test that Pharo cannot load is told. It fails for its user too."

	aBlock
		on: Error
		do: [ :error |
				self answer: {
						('notLoaded' -> aPackageName).
						('message' -> error description asString) } ]
]

{ #category : 'private' }
BrkWorker >> loadClasses: classNames of: aVersion [

	| loader |
	loader := MCPackageLoader new.
	aVersion snapshot definitions do: [ :each |
			((each isClassDefinition or: [ each isMethodDefinition ]) and: [ classNames includes: each className asString ]) ifTrue: [
				loader addDefinition: each ] ].
	loader load
]

{ #category : 'private' }
BrkWorker >> loadTestsFrom: aFolderName [
	"A test class in a package of ordinary code comes alone. The rest of its package stays as it is."

	| repository |
	repository := TonelRepository new
		              directory: aFolderName asFileReference;
		              yourself.
	(job at: 'testPackages') do: [ :each |
			self load: each with: [
					| version |
					version := repository versionFromFileNamed: each.
					MCPackageLoader updatePackage: version package withSnapshot: version snapshot ] ].
	(job at: 'mixedPackages') keysAndValuesDo: [ :package :classNames |
		self load: package with: [ self loadClasses: classNames of: (repository versionFromFileNamed: package) ] ]
]

{ #category : 'private' }
BrkWorker >> loadedPackageNames [
	"The packages that the image did not have before the project came."

	| before |
	before := (job at: 'before') asFileReference contents lines asSet.
	^ (self packageOrganizer packageNames reject: [ :each | (before includes: each asString) or: [ each = 'BreakingChanges-Worker' ] ])
		  collect: [ :each | each asString ]
		  as: Array
]

{ #category : 'private' }
BrkWorker >> nameOf: aContext [
	"`Counter(Bag)>>#add:`: the class of the object that runs the method, and the class that has the method."

	| receiver writer pattern |
	receiver := (aContext objectClass: aContext receiver) name asString.
	writer := aContext method method methodClass name asString.
	pattern := receiver = writer
		           ifTrue: [ '{2}>>#{3}' ]
		           ifFalse: [ '{1}({2})>>#{3}' ].
	^ pattern format: {
			  receiver.
			  writer.
			  aContext method method selector }
]

{ #category : 'private' }
BrkWorker >> namesNeededBy: aName in: aMetacelloVersion [
	"All that comes with a package or a group: what it requires or includes, and what that requires or includes."

	| needs names index |
	needs := Dictionary new.
	aMetacelloVersion packages do: [ :each |
		needs at: each name asString put: (each requires ifNil: [ #(  ) ]) , (each includes ifNil: [ #(  ) ]) ].
	aMetacelloVersion groups do: [ :each | needs at: each name asString put: (each includes ifNil: [ #(  ) ]) ].
	names := OrderedCollection with: aName.
	index := 1.
	[ index <= names size ] whileTrue: [
			(needs at: (names at: index) ifAbsent: [ #(  ) ]) do: [ :each |
				(names includes: each asString) ifFalse: [ names add: each asString ] ].
			index := index + 1 ].
	^ names
]

{ #category : 'private' }
BrkWorker >> packageOrganizer [

	^ self class environment packageOrganizer
]

{ #category : 'private' }
BrkWorker >> packagesBroughtBy: aClassName [
	"Its own packages, and those of the projects that it loads in turn."

	| waiting seen packages |
	waiting := OrderedCollection with: aClassName.
	seen := Set new.
	packages := Set new.
	[ waiting isEmpty ] whileFalse: [
			| next |
			next := waiting removeFirst.
			(seen includes: next) ifFalse: [
					seen add: next.
					packages addAll: (self packagesOfProject: next).
					waiting addAll: (self valueOf: [ :version | version projects collect: [ :each | each className asString ] ] forProject: next) ] ].
	^ packages asArray sorted
]

{ #category : 'jobs' }
BrkWorker >> packagesFor: aGroupName in: aMetacelloVersion [
	"All that a user gets with a group, also the packages that others require."

	| names |
	names := self namesNeededBy: aGroupName asString in: aMetacelloVersion.
	^ (aMetacelloVersion packages collect: [ :each | each name asString ] as: Array) select: [ :each | names includes: each ]
]

{ #category : 'private' }
BrkWorker >> packagesOfProject: aClassName [

	^ self valueOf: [ :version | version packages collect: [ :each | each name asString ] ] forProject: aClassName
]

{ #category : 'private' }
BrkWorker >> packagesThatNeed: aName in: aMetacelloVersion [

	^ (aMetacelloVersion packages collect: [ :each | each name asString ] as: Array) select: [ :each |
		  (self namesNeededBy: each in: aMetacelloVersion) includes: aName ]
]

{ #category : 'jobs' }
BrkWorker >> runJob: aDictionary [
	"The first line says that the image starts, the last one that nothing stopped me."

	job := aDictionary.
	(job at: 'output') asFileReference writeStreamDo: [ :stream |
			output := stream.
			self answer: { ('job' -> (job at: 'job')) }.
			self perform: (job at: 'job') asSymbol.
			self answer: { ('done' -> true) } ]
]

{ #category : 'private' }
BrkWorker >> runTest: aTest named: aName [

	| answer |
	answer := OrderedDictionary new.
	answer at: 'test' put: aName.
	answer at: 'outcome' put: 'passed'.
	[
		aTest resources do: [ :each | each isAvailable ifFalse: [ each signalInitializationError ] ].
		aTest runCaseManaged ]
		on: Error , TestFailure , TestSkipped , Halt
		do: [ :error |
				self write: error on: answer.
				error return ].
	(aTest expectedFailures includes: aTest selector) ifTrue: [ answer at: 'outcome' put: 'expected' ].
	output nextPutAll: (STONJSON toString: answer).
	output lf.
	output flush
]

{ #category : 'jobs' }
BrkWorker >> runTests [
	"Before this, put the tests of another version in the place of mine when the job has some."

	job at: 'folder' ifPresent: [ :folder | self loadTestsFrom: folder ].
	self testClasses do: [ :each | self runTestsOf: each ]
]

{ #category : 'private' }
BrkWorker >> runTestsOf: aTestClass [
	"Some tests of a class can run alone, when `only` names them."

	| only skipped resources tests |
	only := job at: 'only' ifAbsent: [ #(  ) ].
	skipped := job at: 'skipped' ifAbsent: [ #(  ) ].
	resources := Set new.
	tests := [ self testsOf: aTestClass buildSuite ]
		         on: Error
		         do: [ :error |
				         self answer: {
						         ('notLoaded' -> aTestClass name asString).
						         ('message' -> error description asString) }.
				         error return: #(  ) ].
	tests do: [ :each |
			| name |
			name := '{1}>>#{2}' format: {
					        aTestClass name.
					        each selector }.
			((skipped includes: name) or: [ only isNotEmpty and: [ (only includes: name) not ] ]) ifFalse: [
					self answer: { ('started' -> name) }.
					resources addAll: each resources.
					self runTest: each named: name ] ].
	resources do: [ :each |
			[ each reset ]
				on: Error
				do: [ :error | error return ] ]
]

{ #category : 'jobs' }
BrkWorker >> selectors [
	"The messages that the classes answer, for a comparison that knows the classes of Pharo too."

	(job at: 'classes') do: [ :each |
			self answer: { (each -> ((self class environment classNamed: each) ifNil: [ #(  ) ] ifNotNil: [ :class |
						  {
							  (self selectorsOf: class).
							  (self selectorsOf: class class) } ])) } ]
]

{ #category : 'private' }
BrkWorker >> selectorsOf: aBehavior [

	^ (aBehavior allSelectors reject: [ :each | Object canUnderstand: each ]) collect: [ :each | each asString ] as: Array
]

{ #category : 'private' }
BrkWorker >> stackOf: anError [
	"The calls closest to the error, the innermost first."

	| stack context |
	stack := OrderedCollection new.
	context := anError signalerContext.
	[ context isNil or: [ stack size = 25 ] ] whileFalse: [
			stack add: (self nameOf: context).
			context := context sender ].
	^ stack asArray
]

{ #category : 'private' }
BrkWorker >> testClasses [

	| classes |
	classes := OrderedCollection new.
	(job at: 'testClasses') do: [ :each |
			(self class environment classNamed: each) ifNotNil: [ :class |
				((class inheritsFrom: TestCase) and: [ class isAbstract not ]) ifTrue: [ classes add: class ] ] ].
	^ classes
]

{ #category : 'private' }
BrkWorker >> testsOf: aSuite [

	^ aSuite tests flatCollect: [ :each |
			  (each isKindOf: TestSuite)
				  ifTrue: [ self testsOf: each ]
				  ifFalse: [ { each } ] ]
]

{ #category : 'private' }
BrkWorker >> valueOf: aBlock forProject: aClassName [
	"Old projects have a configuration instead of a baseline, and some answer nothing here."

	^ [ (aBlock value: (self class environment at: aClassName asSymbol) version) asArray ]
		  on: Error
		  do: [ :error | #(  ) ]
]

{ #category : 'private' }
BrkWorker >> write: anError on: anAnswer [

	anAnswer at: 'outcome' put: ((anError isKindOf: TestSkipped)
			 ifTrue: [ 'skipped' ]
			 ifFalse: [
					 (anError isKindOf: TestFailure)
						 ifTrue: [ 'failure' ]
						 ifFalse: [ 'error' ] ]).
	anAnswer at: 'exception' put: anError class name asString.
	anAnswer at: 'message' put: ([ (anError messageText ifNil: [ '' ]) asString truncateTo: 400 ]
			 on: Error
			 do: [ :error | error return: '' ]).
	(anError isKindOf: MessageNotUnderstood) ifTrue: [
			anAnswer at: 'receiver' put: anError receiver class name asString.
			anAnswer at: 'selector' put: anError message selector asString ].
	anAnswer at: 'stack' put: (self stackOf: anError)
]
