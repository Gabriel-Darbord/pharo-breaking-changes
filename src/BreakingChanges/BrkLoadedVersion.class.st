"
I am one version of the project, loaded in an image of its own.

I load the baseline as a user does, then ask the image what came in: the groups, the packages and the dependencies. The files alone do not say which packages Pharo loads.

	loaded := workspace load: version named: 'old'.
	loaded isLoaded ifFalse: [ loaded problem ]
"
Class {
	#name : 'BrkLoadedVersion',
	#superclass : 'Object',
	#instVars : [
		'workspace',
		'name',
		'version',
		'folder',
		'image',
		'facts',
		'problem',
		'loadRun',
		'loadedNames',
		'alsoNames',
		'firstProblem',
		'clones'
	],
	#category : 'BreakingChanges-Images',
	#package : 'BreakingChanges',
	#tag : 'Images'
}

{ #category : 'instance creation' }
BrkLoadedVersion class >> workspace: aWorkspace version: aVersion named: aName [

	^ self new setWorkspace: aWorkspace version: aVersion name: aName
]

{ #category : 'loading' }
BrkLoadedVersion >> alsoLoad: names [

	alsoNames := names
]

{ #category : 'private' }
BrkLoadedVersion >> answerFileOf: aJob [

	^ folder / (aJob , '-answer.txt')
]

{ #category : 'asking' }
BrkLoadedVersion >> answersNamed: aJob [
	"The last line can be cut when the process was stopped."

	| file |
	file := self answerFileOf: aJob.
	file exists ifFalse: [ ^ #(  ) ].
	^ file contents lines collect: [ :each |
			  [ STONJSON fromString: each ]
				  on: Error
				  do: [ :error | Dictionary new ] ]
]

{ #category : 'asking' }
BrkLoadedVersion >> answersOf: aCommand named: aJob [

	aCommand run.
	^ self answersNamed: aJob
]

{ #category : 'asking' }
BrkLoadedVersion >> ask: aJob with: associations for: seconds [
	"Give the job to my worker, in a process that is not saved. Answer the lines that it wrote."

	^ self answersOf: (self commandFor: aJob with: associations for: seconds) named: aJob
]

{ #category : 'accessing' }
BrkLoadedVersion >> baselineName [
	"The one that the project tests itself with. Else the one with the shortest name: the others often add something to it."

	| names declared |
	workspace baselineName ifNotNil: [ :given | ^ given ].
	names := version baselines collect: [ :each | each name allButFirst: 'BaselineOf' size ].
	names ifEmpty: [ ^ nil ].
	declared := self declaredBaselineName.
	^ (names includes: declared)
		  ifTrue: [ declared ]
		  ifFalse: [ names detectMin: [ :each | each size ] ]
]

{ #category : 'asking' }
BrkLoadedVersion >> commandFor: aJob with: associations for: seconds [

	| job file |
	job := associations asOrderedDictionary.
	job at: 'job' put: aJob.
	job at: 'output' put: (self answerFileOf: aJob) fullName.
	(self answerFileOf: aJob) ensureDelete.
	file := folder / (aJob , '-job.json').
	file ensureDelete.
	file writeStreamDo: [ :stream | STONJSON put: job onStream: stream ].
	^ (image
		   commandFor:
			   ('((TonelRepository new directory: {1} asFileReference; yourself) versionFromFileNamed: ''BreakingChanges-Worker'') load.
!
BrkWorker run: {2}' format: {
						    workspace workerFolder fullName printString.
						    file fullName printString })
		   named: aJob
		   saving: false)
		  seconds: seconds;
		  yourself
]

{ #category : 'private' }
BrkLoadedVersion >> continuousIntegrationText [
	"The files of smalltalkCI. They are next to the sources, or in a folder of their own."

	| folders files |
	version folder ifNil: [ ^ '' ].
	folders := {
		           version folder.
		           (version folder / '.smalltalkci') } select: [ :each | each exists ].
	files := (folders flatCollect: [ :each | each files ]) select: [ :each | each basename endsWith: '.ston' ].
	^ String cr join: (files collect: [ :each |
				   [ each contents ]
					   on: Error
					   do: [ :error | '' ] ])
]

{ #category : 'private' }
BrkLoadedVersion >> declaredBaselineName [

	^ (self textsAfter: '#baseline' from: $' to: $') ifNotEmpty: [ :texts | texts first ] ifEmpty: [ '' ]
]

{ #category : 'accessing' }
BrkLoadedVersion >> declaredPackageNames [
	"The packages that the baseline names, for this version of Pharo."

	^ facts at: 'packages' ifAbsent: [ #(  ) ]
]

{ #category : 'accessing' }
BrkLoadedVersion >> dependencies [
	"Dictionaries with the name, the project and the repository of each one."

	^ facts at: 'dependencies' ifAbsent: [ #(  ) ]
]

{ #category : 'accessing' }
BrkLoadedVersion >> dependencyPackageNames [

	^ (facts at: 'loaded' ifAbsent: [ #(  ) ]) copyWithoutAll: version packageNames
]

{ #category : 'accessing' }
BrkLoadedVersion >> dependencyVersion [
	"The other projects that came with this one, as one version. Their code is only in the image, so the image writes it."

	| exported packages |
	packages := self dependencyPackageNames asArray.
	packages ifEmpty: [ ^ BrkVersion new ].
	exported := folder / 'dependencies'.
	self
		ask: 'export'
		with: {
				('folder' -> exported fullName).
				('packages' -> packages) }
		for: workspace loadSeconds.
	^ (BrkVersionReader readFolder: exported)
		  label: name , ' dependencies';
		  yourself
]

{ #category : 'private' }
BrkLoadedVersion >> describe [

	| answers |
	answers := self
		           ask: 'describe'
		           with: {
				           ('baseline' -> ('BaselineOf' , self baselineName)).
				           ('before' -> self stockPackagesFile fullName) }
		           for: workspace loadSeconds.
	answers do: [ :each | facts addAll: each ].
	(facts includesKey: 'done') ifFalse: [ problem := 'The image does not say what it loaded' ]
]

{ #category : 'asking' }
BrkLoadedVersion >> errorsOf: codes [
	"For each piece of code, its error or nil. A piece can also end the image; then I go on after it. An image that answers nothing at all is not asked for ever."

	| errors |
	errors := OrderedCollection new.
	[ errors size < codes size ] whileTrue: [
			| answers |
			answers := self ask: 'ask' with: { ('questions' -> (codes allButFirst: errors size) asArray) } for: workspace testSeconds.
			answers ifEmpty: [ BrkError signal: ('The image of the version {1} no longer starts' format: { version label }) ].
			answers do: [ :each | each at: 'error' ifPresent: [ :error | errors add: error ] ].
			errors size < codes size ifTrue: [ errors add: 'It ends the image' ] ].
	^ errors
]

{ #category : 'accessing' }
BrkLoadedVersion >> folder [

	^ folder
]

{ #category : 'accessing' }
BrkLoadedVersion >> groupContents [
	"The packages that each group brings."

	^ facts at: 'contents' ifAbsent: [ Dictionary new ]
]

{ #category : 'accessing' }
BrkLoadedVersion >> groupNames [

	^ facts at: 'groups' ifAbsent: [ #(  ) ]
]

{ #category : 'accessing' }
BrkLoadedVersion >> image [

	^ image
]

{ #category : 'testing' }
BrkLoadedVersion >> isLoaded [

	^ problem isNil and: [ image isNotNil ]
]

{ #category : 'private' }
BrkLoadedVersion >> literalsAfter: aKeyword [

	| names |
	names := Set new.
	(version definedClassNamed: 'BaselineOf' , self baselineName) methods do: [ :method |
			method messages do: [ :each |
					((each selector beginsWith: aKeyword) and: [ each arguments first isLiteralNode ]) ifTrue: [
						names add: each arguments first value asString ] ] ].
	^ names
]

{ #category : 'loading' }
BrkLoadedVersion >> load [
	"The groups of the tests need more than a user does. When they do not load, a user can still have the default group. Each new try begins without the clones of other loads: a server can fail once, and Pharo 15 can fail to use a clone that is already there."

	| attempts |
	self baselineName ifNil: [ ^ problem := 'It has no baseline' ].
	self loadNames: self wantedNames withClones: workspace clones.
	attempts := OrderedCollection new.
	self isLoaded ifFalse: [
			attempts
				addIfNotPresent: self wantedNames;
				addIfNotPresent: self wantedGroups;
				addIfNotPresent: #( 'default' ) ].
	[ self isLoaded or: [ attempts isEmpty ] ] whileFalse: [
			self loadNames: attempts removeFirst withClones: (workspace emptyClonesFor: name).
			firstProblem ifNil: [ firstProblem := problem ] ].
	self isLoaded ifTrue: [ self describe ]
]

{ #category : 'accessing' }
BrkLoadedVersion >> loadExpressionFor: names from: aFolderName [

	^ 'Metacello new
	baseline: {1};
	repository: {2};
	onConflictUseIncoming;
	onWarningLog;
	ignoreImage;
	load: {3}' format: {
			  self baselineName printString.
			  ('tonel://' , aFolderName) printString.
			  names printString }
]

{ #category : 'loading' }
BrkLoadedVersion >> loadNames: names withClones: aFileReference [

	problem := nil.
	loadedNames := names.
	clones := aFileReference.
	workspace cleanClones.
	image := workspace stockImage copyTo: folder.
	loadRun := image runAndSave: (self loadScriptFor: names) named: 'load' for: workspace loadSeconds.
	loadRun succeeded ifFalse: [ problem := loadRun message ]
]

{ #category : 'accessing' }
BrkLoadedVersion >> loadRun [
	"How the load ended."

	^ loadRun
]

{ #category : 'accessing' }
BrkLoadedVersion >> loadScriptFor: names [

	^ '"Load {1} as a user does."
IceLibgitRepository shareRepositoriesBetweenImages: true.
IceLibgitRepository sharedRepositoriesLocation: {2} asFileReference ensureCreateDirectory.
{3} asFileReference writeStreamDo: [ :stream |
	Smalltalk packageOrganizer packageNames do: [ :each | stream << each; lf ] ].
{4}' format: {
			  self baselineName.
			  clones fullName printString.
			  self stockPackagesFile fullName printString.
			  (self loadExpressionFor: names from: version sourceFolder fullName) }
]

{ #category : 'accessing' }
BrkLoadedVersion >> loadedNames [
	"The groups and packages that I asked Metacello for."

	^ loadedNames
]

{ #category : 'accessing' }
BrkLoadedVersion >> name [

	^ name
]

{ #category : 'accessing' }
BrkLoadedVersion >> packageNames [
	"The packages of the project that Pharo loaded."

	| loaded |
	loaded := (facts at: 'loaded' ifAbsent: [ #(  ) ]) asSet.
	^ version packageNames select: [ :each | loaded includes: each ]
]

{ #category : 'printing' }
BrkLoadedVersion >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: name;
		nextPut: $)
]

{ #category : 'accessing' }
BrkLoadedVersion >> problem [
	"Why I did not load, or nil."

	^ problem
]

{ #category : 'asking' }
BrkLoadedVersion >> run: aSnippet named: aName [
	"In a new process, which starts as the user would start it."

	^ image run: aSnippet script named: aName for: workspace scriptSeconds
]

{ #category : 'asking' }
BrkLoadedVersion >> runTests: associations for: seconds [
	"The results, by the name of the test. A test that ends the image is a crash, and the others run in another process."

	| results lost |
	results := Dictionary new.
	lost := OrderedCollection new.
	[
		| answers started |
		started := nil.
		answers := self ask: 'runTests' with: associations , { ('skipped' -> (results keys , lost) asArray) } for: seconds.
		answers do: [ :each |
				each at: 'started' ifPresent: [ :test | started := test ].
				each at: 'test' ifPresent: [ :test |
						results at: test put: (BrkTestResult from: each).
						started := nil ] ].
		started ifNotNil: [
				lost add: started.
				results at: started put: (BrkTestResult from: {
							 ('test' -> started).
							 ('outcome' -> 'crash').
							 ('message' -> 'It ended the image, or did not end in time') } asDictionary) ].
		started isNotNil and: [ lost size < 5 ] ] whileTrue.
	^ results
]

{ #category : 'initialization' }
BrkLoadedVersion >> setWorkspace: aWorkspace version: aVersion name: aName [

	workspace := aWorkspace.
	version := aVersion.
	name := aName.
	folder := workspace folder / aName.
	facts := Dictionary new
]

{ #category : 'private' }
BrkLoadedVersion >> stockPackagesFile [

	^ folder / 'packages-before.txt'
]

{ #category : 'private' }
BrkLoadedVersion >> textsAfter: aKey from: aCharacter to: anotherCharacter [
	"The files hold objects of classes that this image does not have, so I do not read them as STON."

	| stream texts |
	stream := self continuousIntegrationText readStream.
	texts := OrderedCollection new.
	[
		stream upToAll: aKey.
		stream atEnd ] whileFalse: [
			stream upTo: aCharacter.
			texts add: (stream upTo: anotherCharacter) ].
	^ texts
]

{ #category : 'accessing' }
BrkLoadedVersion >> unloadedPackageNames [

	^ version packageNames copyWithoutAll: self packageNames
]

{ #category : 'accessing' }
BrkLoadedVersion >> version [

	^ version
]

{ #category : 'private' }
BrkLoadedVersion >> wantedGroups [
	"The groups that the project tests itself with, else one that usually holds everything. The default group is always there: it is what most users load."

	| names written separators |
	workspace groups ifNotNil: [ :given | ^ given ].
	written := self writtenGroups.
	names := Set new.
	separators := '#''"], ' , String crlf , String tab.
	(self textsAfter: '#load ' from: $[ to: $]) do: [ :each |
		names addAll: ((each findTokens: separators) select: [ :group | written includes: group ]) ].
	names ifEmpty: [
			(#( 'CI' 'ci' 'All' 'all' 'Tests' 'tests' 'Test' 'test' 'Development' 'development' )
				 detect: [ :each | written includes: each ]
				 ifNone: [ nil ]) ifNotNil: [ :group | names add: group ] ].
	names add: 'default'.
	^ names asArray sort
]

{ #category : 'loading' }
BrkLoadedVersion >> wantedNames [
	"What the other version loaded must come here too, when it is still there. Else a package that only changed its group would seem to be gone."

	| written |
	alsoNames ifNil: [ ^ self wantedGroups ].
	written := self writtenGroups , self writtenPackages.
	^ (self wantedGroups asSet , (alsoNames select: [ :each | written includes: each ])) asArray sort
]

{ #category : 'accessing' }
BrkLoadedVersion >> warning [
	"What I could not load, in one sentence, or nil."

	| missing |
	self isLoaded ifFalse: [ ^ nil ].
	missing := self wantedGroups copyWithoutAll: loadedNames.
	missing ifEmpty: [ ^ nil ].
	^ 'Of the version {1}, these groups do not load: {2}. Pharo says: {3}' format: {
			  version label.
			  (', ' join: (missing collect: [ :each | '`' , each , '`' ])).
			  firstProblem }
]

{ #category : 'private' }
BrkLoadedVersion >> writtenGroups [
	"The names of groups in the code of the baseline. It is not loaded yet."

	^ self literalsAfter: 'group:'
]

{ #category : 'private' }
BrkLoadedVersion >> writtenPackages [
	"The names of packages in the code of the baseline."

	^ self literalsAfter: 'package:'
]
