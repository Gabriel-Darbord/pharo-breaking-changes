"
I check the answer of the tool for one pair of versions with the old tests. I share the code that starts images and loads projects, and nothing of the comparison.

1. I make a third version: the files of the new one, where the old test packages take the place of the new ones.
2. I run the old tests in it, and in the old version. A test that fails there too, or that does not end in the same way twice, does not count.
3. I find the cause of each failure: a class that is not there, a message not understood, a wrong number of arguments, or a new message to an object of the tests that does not know it. The answer must have all these. I also say when the old version did not understand the message either, because the tool can hardly find that one. All the rest is a change of behaviour.

	judge := BrkJudge for: check answer: answer.
	judge run.
	judge misses
"
Class {
	#name : 'BrkJudge',
	#superclass : 'Object',
	#instVars : [
		'workspace',
		'old',
		'new',
		'answer',
		'mixed',
		'files',
		'failures',
		'unstable',
		'problems',
		'count'
	],
	#category : 'BreakingChanges-Evaluation',
	#package : 'BreakingChanges-Evaluation'
}

{ #category : 'instance creation' }
BrkJudge class >> for: aCheck answer: aDictionary [
	"The answer is the JSON that a user gets, so that I judge what is told."

	^ self new setCheck: aCheck answer: aDictionary
]

{ #category : 'accessing' }
BrkJudge >> asJSON [

	^ OrderedDictionary new
		  at: 'passedBefore' put: count;
		  at: 'problems' put: problems asArray;
		  at: 'unstable' put: unstable asArray;
		  at: 'failures' put: (failures collect: [ :each | each ] as: Array);
		  yourself
]

{ #category : 'causes' }
BrkJudge >> causeOf: aFailure knowing: facts [

	(self questionsAbout: aFailure) do: [ :question |
			| fact |
			fact := facts
				        detect: [ :each |
				        (each at: 'class') = (question at: 'class') and: [ (each at: 'selector') = (question at: 'selector') ] ]
				        ifNone: [ nil ].
			(fact isNotNil and: [ fact at: 'exists' ]) ifTrue: [
					(question at: 'selector') ifNil: [
							^ {
								  ('kind' -> 'missing class').
								  ('class' -> (question at: 'class')).
								  ('package' -> (fact at: 'classPackage')) } asDictionary ].
					(fact at: 'understands') ifTrue: [
							^ {
								  ('kind' -> 'message not understood').
								  ('class' -> (question at: 'class')).
								  ('selector' -> (question at: 'selector')).
								  ('ancestors' -> (fact at: 'ancestors')).
								  ('package' -> (fact at: 'package')) } asDictionary ].
					(self isOfTests: (question at: 'class')) ifTrue: [
							^ {
								  ('kind' -> 'new message').
								  ('class' -> (question at: 'class')).
								  ('selector' -> (question at: 'selector')) } asDictionary ] ] ].
	(aFailure at: 'exception') = 'ArgumentsCountMismatch' ifTrue: [
			^ {
				  ('kind' -> 'number of arguments').
				  ('stack' -> (aFailure at: 'stack')) } asDictionary ].
	(aFailure includesKey: 'receiver') ifTrue: [ ^ self causeOfMessageNeverUnderstood: aFailure ].
	^ { ('kind' -> 'behaviour') } asDictionary
]

{ #category : 'causes' }
BrkJudge >> causeOfMessageNeverUnderstood: aFailure [
	"The old version did not understand it either: another object is there now, one of a new class or nil. The report must have this too, because the code of a user ends in the same way."

	| class |
	class := aFailure at: 'receiver'.
	^ {
		  ('kind' -> 'message never understood').
		  ('class' -> class).
		  ('selector' -> (aFailure at: 'selector')).
		  ('ancestors' -> { (class copyReplaceAll: ' class' with: '') }) } asDictionary
]

{ #category : 'private' }
BrkJudge >> copy: aFileReference to: anotherFileReference [

	self shell: {
			'cp'.
			'-R'.
			aFileReference fullName.
			anotherFileReference fullName }
]

{ #category : 'causes' }
BrkJudge >> does: aBreak tell: aCause [

	(aCause at: 'kind') = 'missing class' ifTrue: [
			^ ((aBreak at: 'class' ifAbsent: [ nil ]) = (aCause at: 'class') and: [ (aBreak at: 'kind') = 'class-removed' ]) or: [
				  (aBreak at: 'lost' ifAbsent: [ #(  ) ]) includes: (aCause at: 'class') ] ].
	(aCause at: 'kind') = 'number of arguments' ifTrue: [
			^ (aBreak at: 'selector' ifAbsent: [ nil ]) isNotNil and: [
				  (aCause at: 'stack') anySatisfy: [ :each | each endsWith: '#' , (aBreak at: 'selector') ] ] ].
	(aCause at: 'kind') = 'new message' ifTrue: [
			^ (#( 'message-required' 'method-abstract' ) includes: (aBreak at: 'kind')) and: [
				  (aBreak at: 'selector') = (aCause at: 'selector') ] ].
	^ self does: aBreak tellMethod: aCause
]

{ #category : 'causes' }
BrkJudge >> does: aBreak tellMethod: aCause [
	"In the answer, a dependency lost names like `Counter>>#add:`, and a class that lost its superclass only selectors."

	| ancestors selector lost |
	ancestors := aCause at: 'ancestors'.
	selector := aCause at: 'selector'.
	lost := aBreak at: 'lost' ifAbsent: [ #(  ) ].
	(lost anySatisfy: [ :each |
		 (each endsWith: '>>#' , selector) and: [ ancestors includes: ((each copyUpTo: $>) copyReplaceAll: ' class' with: '') ] ])
		ifTrue: [ ^ true ].
	(ancestors includes: (aBreak at: 'class' ifAbsent: [ nil ])) ifFalse: [ ^ false ].
	^ (aBreak at: 'selector' ifAbsent: [ nil ]) = selector or: [ lost includes: selector ]
]

{ #category : 'loading' }
BrkJudge >> emptyPackage: aFolder [

	aFolder children reject: [ :each | each basename = 'package.st' ] thenDo: [ :each | self remove: each ]
]

{ #category : 'private' }
BrkJudge >> failed: aName in: results [

	^ ((results at: aName ifAbsent: [ ^ true ]) at: 'passed') not
]

{ #category : 'causes' }
BrkJudge >> findCauses [
	"The old image says what the old version understood."

	| questions facts |
	questions := failures flatCollect: [ :each | self questionsAbout: each ].
	facts := (self
		          record: {
				          ('tests' -> #(  )).
				          ('only' -> #(  )).
				          ('skip' -> #(  )).
				          ('questions' -> questions asArray) }
		          in: old image) select: [ :each | each includesKey: 'exists' ].
	failures do: [ :each | each at: 'cause' put: (self causeOf: each knowing: facts) ].
	failures do: [ :each | each at: 'found' put: (self isFound: (each at: 'cause')) ]
]

{ #category : 'causes' }
BrkJudge >> isFound: aCause [
	"Whether one break of the answer names it. A behaviour is not looked for."

	| kind |
	kind := aCause at: 'kind'.
	kind = 'behaviour' ifTrue: [ ^ nil ].
	^ (answer at: 'breaks') anySatisfy: [ :each | (each at: 'verdict') ~= 'harmless' and: [ self does: each tell: aCause ] ]
]

{ #category : 'causes' }
BrkJudge >> isOfTests: aClassName [
	"The class of a test, or one beside it such as a mock. The author of the project wrote it as a user would."

	^ files isOfTests: (aClassName copyReplaceAll: ' class' with: '')
]

{ #category : 'private' }
BrkJudge >> keepStable: names from: after [

	| again before |
	again := self runTestsIn: mixed only: names.
	before := self runTestsIn: old image only: names.
	failures := OrderedCollection new.
	unstable := OrderedCollection new.
	names do: [ :each |
			((self failed: each in: again) and: [ (self failed: each in: before) not ])
				ifTrue: [ failures add: (after at: each ifAbsent: [ self lostTest: each ]) ]
				ifFalse: [ unstable add: each ] ]
]

{ #category : 'loading' }
BrkJudge >> loadMixedVersion [

	| folder loaded |
	folder := self writeMixedFiles.
	loaded := workspace
		          load: ((BrkVersionReader readFolder: folder)
				           label: 'mixed';
				           yourself)
		          named: 'mixed'
		          with: old loadedNames , old packageNames.
	loaded isLoaded ifFalse: [
			problems add: 'The new code does not load with the old tests: ' , loaded problem.
			^ false ].
	mixed := loaded image.
	^ true
]

{ #category : 'private' }
BrkJudge >> lostTest: aName [

	^ {
		  ('test' -> aName).
		  ('passed' -> false).
		  ('exception' -> 'Not loaded').
		  ('message' -> '').
		  ('undeclared' -> (self parentOf: aName)).
		  ('stack' -> #(  )) } asDictionary
]

{ #category : 'accessing' }
BrkJudge >> misses [

	^ failures select: [ :each | (each at: 'found') = false ]
]

{ #category : 'private' }
BrkJudge >> parentOf: aTestName [
	"A test class is lost when Pharo cannot find its superclass."

	^ { (files superclassOf: (aTestName copyUpTo: $>)) }
]

{ #category : 'causes' }
BrkJudge >> questionsAbout: aFailure [

	| questions |
	questions := (aFailure at: 'undeclared')
		             collect: [ :each |
				             {
					             ('class' -> each).
					             ('selector' -> nil) } asDictionary ]
		             as: OrderedCollection.
	aFailure at: 'receiver' ifPresent: [ :class |
			questions add: {
					('class' -> class).
					('selector' -> (aFailure at: 'selector')) } asDictionary ].
	^ questions
]

{ #category : 'private' }
BrkJudge >> record: associations in: anImage [

	| job answerFile file |
	answerFile := anImage folder / 'judge-answer.txt'.
	answerFile ensureDelete.
	file := anImage folder / 'judge-job.json'.
	file ensureDelete.
	job := associations asOrderedDictionary.
	job
		at: 'output' put: answerFile fullName;
		at: 'folder' put: old version sourceFolder fullName;
		at: 'packages' put: (files testPackages collect: [ :each | each basename ] as: Array).
	file writeStreamDo: [ :stream |
			((STON writer on: stream)
				 jsonMode: true;
				 yourself)
				referencePolicy: #ignore;
				nextPut: job ].
	anImage
		run: ('((TonelRepository new directory: {1} asFileReference; yourself) versionFromFileNamed: ''BreakingChanges-Judge'') load.
!
BrkTestRecorder run: {2}' format: {
					 self recorderFolder fullName printString.
					 file fullName printString })
		named: 'judge'
		for: workspace testSeconds.
	answerFile exists ifFalse: [ BrkError signal: 'The judge gets no answer' ].
	^ answerFile contents lines collect: [ :each |
			  [ STONJSON fromString: each ]
				  on: Error
				  do: [ :error | Dictionary new ] ]
]

{ #category : 'private' }
BrkJudge >> recorderFolder [

	| folder package |
	folder := workspace folder / 'recorder'.
	folder exists ifTrue: [ ^ folder ].
	package := MCPackage named: 'BreakingChanges-Judge'.
	TonelWriter
		fileOut: (MCVersion new
				 setPackage: package
				 info: MCVersionInfo new
				 snapshot: package snapshot
				 dependencies: #(  ))
		on: folder ensureCreateDirectory.
	^ folder
]

{ #category : 'private' }
BrkJudge >> remove: aFileReference [

	self shell: {
			'rm'.
			'-rf'.
			aFileReference fullName }
]

{ #category : 'running' }
BrkJudge >> run [

	| before after suspects |
	self loadMixedVersion ifFalse: [ ^ self ].
	before := self runTestsIn: old image only: #(  ).
	count := before count: [ :each | each at: 'passed' ].
	after := self runTestsIn: mixed only: #(  ).
	suspects := (before keys select: [ :each | ((before at: each) at: 'passed') and: [ self failed: each in: after ] ]) asArray
		            sorted.
	suspects ifEmpty: [ ^ self ].
	self keepStable: suspects from: after.
	self findCauses
]

{ #category : 'running' }
BrkJudge >> runTestsIn: anImage only: names [
	"The results by the name of the test. A test that ends the image counts as a failure, and the others run in another process."

	| results lost |
	results := Dictionary new.
	lost := 0.
	[
		| started |
		started := nil.
		(self
			 record: {
					 ('tests' -> files testClasses).
					 ('only' -> names).
					 ('skip' -> results keys asArray).
					 ('questions' -> #(  )) }
			 in: anImage) do: [ :each |
				each at: 'started' ifPresent: [ :name | started := name ].
				each at: 'test' ifPresent: [ :name |
						results at: name put: each.
						started := nil ] ].
		started ifNotNil: [
				lost := lost + 1.
				results at: started put: {
						('test' -> started).
						('passed' -> false).
						('exception' -> 'Crash').
						('message' -> '').
						('undeclared' -> #(  )).
						('stack' -> #(  )) } asDictionary ].
		started isNotNil and: [ lost < 5 ] ] whileTrue.
	^ results
]

{ #category : 'initialization' }
BrkJudge >> setAnswer: aDictionary [

	answer := aDictionary
]

{ #category : 'initialization' }
BrkJudge >> setCheck: aCheck answer: aDictionary [

	workspace := aCheck workspace.
	old := aCheck old.
	new := aCheck new.
	answer := aDictionary.
	count := 0.
	failures := #(  ).
	unstable := #(  ).
	problems := OrderedCollection new.
	files := BrkTestFiles in: old version sourceFolder
]

{ #category : 'private' }
BrkJudge >> shell: arguments [

	| run |
	run := (BrkCommand arguments: arguments in: workspace folder)
		       seconds: 300;
		       run.
	run succeeded ifFalse: [ BrkError signal: run message ]
]

{ #category : 'loading' }
BrkJudge >> writeMixedFiles [
	"The new code with the old tests. A test package that only the new version has stays, without its content: the new baseline can name it."

	| folder sources |
	folder := workspace folder / 'mixed-files'.
	self remove: folder.
	self copy: new version folder to: folder.
	sources := folder resolve: (new version sourceFolder relativeTo: new version folder).
	(BrkTestFiles in: sources) testPackages do: [ :each | self emptyPackage: each ].
	files testPackages do: [ :each |
			self remove: sources / each basename.
			self copy: each to: sources / each basename ].
	files testFilesElsewhere do: [ :each |
		(sources / each parent basename) exists ifTrue: [ self copy: each to: sources / each parent basename / each basename ] ].
	^ folder
]
