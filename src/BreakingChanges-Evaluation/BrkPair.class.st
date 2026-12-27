"
I am two neighbouring versions of a public project, in one version of Pharo. I run the tool on them, then two judges that do not trust it:

- `BrkJudge` runs the old tests with the new code, and looks for each break that they meet in the answer;
- I load both versions again, in new images, and run there the proof of each certain break.

I write what I find in one JSON file. `BrkEvaluation` makes the tables from many of them.

	(BrkPair from: { 'project' -> 'Buoy'. 'repository' -> 'https://github.com/ba-st/Buoy.git'. 'old' -> 'v8.4.0'. 'new' -> 'v8.5.0'. 'pharo' -> '13' } asDictionary)
		runWith: stockImage in: 'work' asFileReference
"
Class {
	#name : 'BrkPair',
	#superclass : 'Object',
	#instVars : [
		'project',
		'repository',
		'oldTag',
		'newTag',
		'pharo',
		'workspace',
		'check',
		'answer',
		'judge',
		'replays',
		'seconds'
	],
	#category : 'BreakingChanges-Evaluation',
	#package : 'BreakingChanges-Evaluation'
}

{ #category : 'instance creation' }
BrkPair class >> from: aDictionary [

	^ self new setDictionary: aDictionary
]

{ #category : 'instance creation' }
BrkPair class >> readFrom: aFileName [
	"All the pairs of a file like `evaluation/pairs.json`."

	^ (aFileName asFileReference readStreamDo: [ :stream | STONJSON fromStream: stream ]) collect: [ :each | self from: each ]
]

{ #category : 'running' }
BrkPair class >> run: aName from: aFileName local: aFolderName in: aWorkFolder [
	"The script `scripts/evaluate.sh` calls me, once in a process for each pair. The local folder is the one that `breaking-changes install` made."

	| pair local |
	pair := (self readFrom: aFileName) detect: [ :each | each name = aName ].
	local := aFolderName asFileReference / 'pharo' / pair pharo.
	^ pair runWith: (BrkImage vm: (local / 'vm.txt') contents trimBoth file: local / 'Pharo.image') in: aWorkFolder asFileReference
]

{ #category : 'writing' }
BrkPair >> asJSON [

	^ OrderedDictionary new
		  at: 'project' put: project;
		  at: 'old' put: oldTag;
		  at: 'new' put: newTag;
		  at: 'pharo' put: pharo;
		  at: 'seconds' put: seconds;
		  at: 'authorLevel' put: self authorLevel;
		  at: 'answer' put: answer;
		  at: 'judge' put: (judge ifNotNil: [ judge asJSON ]);
		  at: 'replays' put: replays asArray;
		  yourself
]

{ #category : 'accessing' }
BrkPair >> authorLevel [
	"What the author promised with the number."

	| old new |
	old := BrkVersionNumber from: oldTag.
	new := BrkVersionNumber from: newTag.
	^ (old isNotNil and: [ new isNotNil ]) ifTrue: [ (old levelTo: new) asString ]
]

{ #category : 'private' }
BrkPair >> cloneIn: aFolder [
	"One for each version of Pharo, because these run at the same time."

	| clone run |
	clone := aFolder / (project , '-' , pharo).
	clone exists ifTrue: [ ^ clone ].
	run := (BrkCommand
		        arguments: {
				        'git'.
				        'clone'.
				        '--quiet'.
				        repository.
				        clone fullName }
		        in: aFolder ensureCreateDirectory)
		       seconds: 900;
		       run.
	run succeeded ifFalse: [ BrkError signal: run message ].
	^ clone
]

{ #category : 'running' }
BrkPair >> compareIn: aFolder [

	| git |
	git := BrkGitProject in: (self cloneIn: aFolder / 'projects').
	check := BrkCheck in: workspace.
	check
		old: (git export: oldTag to: workspace folder / 'old-files') label: oldTag;
		new: (git export: newTag to: workspace folder / 'new-files') label: newTag;
		run.
	answer := STONJSON fromString: (BrkAnswerFile for: check) contents.
	BrkDocument writeAllFor: check in: (aFolder / 'answers' / self name) ensureCreateDirectory
]

{ #category : 'private' }
BrkPair >> load: aLoadedVersion withClones: aFileReference [

	| image run |
	image := workspace stockImage copyTo: workspace folder / ('again-' , aLoadedVersion name).
	run := image
		       runAndSave: ('IceLibgitRepository shareRepositoriesBetweenImages: true.
IceLibgitRepository sharedRepositoriesLocation: {1} asFileReference.
{2}' format: {
					        aFileReference fullName printString.
					        (aLoadedVersion loadExpressionFor: aLoadedVersion loadedNames from: aLoadedVersion version sourceFolder fullName) })
		       named: 'load'
		       for: workspace loadSeconds.
	run succeeded ifFalse: [ BrkError signal: run message ].
	^ image
]

{ #category : 'private' }
BrkPair >> loadAgain: aLoadedVersion [
	"The tool tries a load that failed again without the clones of other loads, and so do I."

	workspace cleanClones.
	^ [ self load: aLoadedVersion withClones: workspace clones ]
		  on: BrkError
		  do: [ self load: aLoadedVersion withClones: (workspace emptyClonesFor: 'again-' , aLoadedVersion name) ]
]

{ #category : 'accessing' }
BrkPair >> name [

	^ '{1}_{2}_{3}_{4}' format: {
			  project.
			  oldTag.
			  newTag.
			  pharo }
]

{ #category : 'accessing' }
BrkPair >> pharo [

	^ pharo
]

{ #category : 'running' }
BrkPair >> problemOfLoading: aLoadedVersion [

	^ [
		  self loadAgain: aLoadedVersion.
		  nil ]
		  on: BrkError
		  do: [ :error | error messageText ]
]

{ #category : 'running' }
BrkPair >> replayLoadsFor: certain [
	"The proof is the load itself."

	| before after |
	before := self problemOfLoading: check old.
	after := self problemOfLoading: check new.
	replays := certain collect: [ :each |
			           {
				           ('subject' -> (each at: 'subject')).
				           ('public' -> (each at: 'public')).
				           ('old' -> before isNil).
				           ('new' -> after isNil).
				           ('message' -> (before ifNil: [ after ])) } asOrderedDictionary ]
]

{ #category : 'running' }
BrkPair >> replayProofs [
	"In two images that are loaded again. Nothing of the tool ever ran in them."

	| certain oldImage newImage |
	certain := (answer at: 'breaks') select: [ :each | (each at: 'verdict') = 'certain' ].
	certain ifEmpty: [ ^ self ].
	check isComplete ifFalse: [ ^ self replayLoadsFor: certain ].
	oldImage := self loadAgain: check old.
	newImage := self loadAgain: check new.
	replays := certain collect: [ :each |
			           | code before after |
			           code := ((each at: 'proof') at: 'code') copyReplaceAll: '!' with: '!!'.
			           before := oldImage run: code named: 'replay' for: 60.
			           after := newImage run: code named: 'replay' for: 60.
			           {
				           ('subject' -> (each at: 'subject')).
				           ('public' -> (each at: 'public')).
				           ('old' -> before succeeded).
				           ('new' -> after succeeded).
				           ('message' -> (before succeeded
					             ifTrue: [ after message ]
					             ifFalse: [ before message ])) } asOrderedDictionary ]
]

{ #category : 'running' }
BrkPair >> runWith: anImage in: aFolder [
	"The folder keeps the clones and the results. The images go away at the end."

	| folder start |
	start := DateAndTime now.
	folder := aFolder / 'pairs' / self name.
	workspace := (BrkWorkspace folder: folder stockImage: anImage)
		             clones: aFolder / ('clones-' , pharo);
		             testSeconds: 300;
		             yourself.
	[
		self compareIn: aFolder.
		check isComplete ifTrue: [
				judge := BrkJudge for: check answer: answer.
				judge run ].
		self replayProofs ] ensure: [
			seconds := (DateAndTime now - start) asSeconds.
			(BrkCommand
				 arguments: {
						 'rm'.
						 '-rf'.
						 folder fullName }
				 in: aFolder)
				seconds: 300;
				run ].
	self writeIn: aFolder / 'results'
]

{ #category : 'initialization' }
BrkPair >> setDictionary: aDictionary [

	project := aDictionary at: 'project'.
	repository := aDictionary at: 'repository'.
	oldTag := aDictionary at: 'old'.
	newTag := aDictionary at: 'new'.
	pharo := aDictionary at: 'pharo'.
	replays := #(  )
]

{ #category : 'writing' }
BrkPair >> writeIn: aFolder [

	| file |
	file := aFolder ensureCreateDirectory / (self name , '.json').
	file ensureDelete.
	file writeStreamDo: [ :stream |
			((STON writer on: stream)
				 jsonMode: true;
				 yourself)
				referencePolicy: #ignore;
				prettyPrint: true;
				nextPut: self asJSON ]
]
