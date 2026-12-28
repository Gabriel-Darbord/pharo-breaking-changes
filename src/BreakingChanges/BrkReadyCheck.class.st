"
I ask, for some projects, whether the new version selection of Metacello can resolve them. No code of the projects is loaded.

Each project has a process of its own with a time limit, and `jobs` of them run at the same time. A project that fails, or that never ends, gives an answer that says so, and stops none of the others.

	(BrkReadyCheck stockImage: image in: 'work' asFileReference clones: 'clones' asFileReference)
		jobs: 2;
		run: { (BrkReadyProject named: 'moosetechnology/Moose') }
"
Class {
	#name : 'BrkReadyCheck',
	#superclass : 'Object',
	#instVars : [
		'stockImage',
		'folder',
		'clones',
		'seconds',
		'jobs',
		'progress',
		'images',
		'pharo'
	],
	#category : 'BreakingChanges-Ready',
	#package : 'BreakingChanges',
	#tag : 'Ready'
}

{ #category : 'instance creation' }
BrkReadyCheck class >> stockImage: anImage in: aFolder clones: anotherFolder [
	"The image is a clean one. The first folder is for this run only, and the second one stays."

	^ self new setStockImage: anImage folder: aFolder clones: anotherFolder
]

{ #category : 'private' }
BrkReadyCheck >> forEach: aCollection atOnce: anInteger do: aBlock [
	"Run the block for each project, some at the same time. It gets the project and a number from 1 to `anInteger`, which no other one has at that moment. An error is the problem of its project alone."

	| waiting lock done count |
	waiting := aCollection readStream.
	lock := Mutex new.
	done := Semaphore new.
	count := anInteger min: aCollection size.
	1 to: count do: [ :lane |
		[
			[
				| project |
				[ (project := lock critical: [ waiting next ]) isNotNil ] whileTrue: [
					[ aBlock value: project value: lane ]
						on: Error
						do: [ :error | project problem: 'The check fails: ' , error description ] ] ] ensure: [ done signal ] ] fork ].
	count timesRepeat: [ done wait ]
]

{ #category : 'accessing' }
BrkReadyCheck >> images: aCollection [
	"Those that already have my worker. One project runs in each of them at a time."

	images := aCollection
]

{ #category : 'initialization' }
BrkReadyCheck >> initialize [

	super initialize.
	seconds := 300.
	jobs := 3.
	progress := [ :text |  ]
]

{ #category : 'accessing' }
BrkReadyCheck >> jobs: anInteger [
	"How many images run at the same time."

	jobs := anInteger
]

{ #category : 'accessing' }
BrkReadyCheck >> marks [

	^ folder / 'marks'
]

{ #category : 'accessing' }
BrkReadyCheck >> pharo [
	"The version of the Pharo of my images, once they are ready."

	^ pharo
]

{ #category : 'private' }
BrkReadyCheck >> prepareImages: anInteger [
	"The first copy gets my worker, and the others are copies of it. Each one has a folder of its own, because Pharo writes beside its image."

	| first run |
	first := stockImage copyTo: folder / 'image-1'.
	run := first
		       runAndSave:
			       ('((TonelRepository new directory: {1} asFileReference; yourself) versionFromFileNamed: ''BreakingChanges-Resolver'') load.
!
Stdio stdout nextPutAll: ''The answer is '', BrkRepairedResolution isPossible printString; lf.
Stdio stdout nextPutAll: ''The version is '', SystemVersion current printString; lf' format:
				        { (BrkWorkspace writePackage: 'BreakingChanges-Resolver' in: folder / 'worker') fullName printString })
		       named: 'prepare'
		       for: 120.
	(run log includesSubstring: 'The answer is false') ifTrue: [
		BrkError signal: 'This needs Pharo 15 or later, which has the new version selection. Run: breaking-changes install 15' ].
	(run log includesSubstring: 'The answer is true') ifFalse: [
		BrkError signal: 'The image of Pharo cannot be prepared: ' , run message ].
	pharo := ((run log lines detect: [ :each | each beginsWith: 'The version is ' ]) withoutPrefix: 'The version is ') trimBoth.
	images := { first } , ((2 to: anInteger) collect: [ :each | first copyTo: folder / ('image-' , each asString) ])
]

{ #category : 'running' }
BrkReadyCheck >> prepareImagesFor: projects [
	"First, so that a Pharo without the new version selection is told before the work."

	self prepareImages: (jobs min: projects size)
]

{ #category : 'private' }
BrkReadyCheck >> problemOf: aRun [
	"The status is the one of a program that was stopped at its limit."

	aRun status = 137 ifTrue: [ ^ 'The resolver did not end in {1} seconds' format: { seconds } ].
	^ 'The image ended without an answer: ' , aRun message
]

{ #category : 'accessing' }
BrkReadyCheck >> progress: aBlock [
	"It gets one line of text for each step."

	progress := aBlock
]

{ #category : 'running' }
BrkReadyCheck >> read: projects [
	"Bring the clones up to date, and choose what the caller did not. A server answers several questions at the same time, so more commands run than images."

	| cloneFolder |
	progress value: ('read {1}' format: {
				 (projects size = 1
					  ifTrue: [ projects first name ]
					  ifFalse: [ projects size printString , ' repositories' ]) }).
	cloneFolder := BrkCloneFolder in: clones marks: self marks.
	self forEach: projects atOnce: 8 do: [ :project :lane |
		project problem ifNil: [
			(BrkCommand
				 arguments: {
					 'sh'.
					 '-c'.
					 (cloneFolder scriptFor: project name) }
				 in: folder)
				seconds: seconds;
				run.
			(cloneFolder problemOf: project name)
				ifNil: [ project readIn: clones ]
				ifNotNil: [ :problem | project problem: 'The repository cannot be read: ' , problem ] ] ]
]

{ #category : 'running' }
BrkReadyCheck >> resolve: projects [

	| left done |
	left := projects select: [ :each | each problem isNil and: [ each version isNotNil ] ].
	done := 0.
	self forEach: left atOnce: images size do: [ :project :lane |
		self resolve: project with: (images at: lane).
		done := done + 1.
		progress value: ('{1} of {2}: {3}, {4}' format: {
			 done.
			 left size.
			 project label.
			 project state }) ]
]

{ #category : 'running' }
BrkReadyCheck >> resolve: aProject with: anImage [

	| name job output copies run |
	name := aProject name copyReplaceAll: '/' with: '__'.
	output := folder / (name , '-answer.json').
	copies := folder / (name , '-copies').
	job := aProject job
		       at: 'clones' put: clones fullName;
		       at: 'marks' put: self marks fullName;
		       at: 'copies' put: copies fullName;
		       at: 'output' put: output fullName;
		       yourself.
	folder / (name , '-job.json') writeStreamDo: [ :stream | STONJSON put: job onStream: stream ].
	run := anImage
		       run: ('BrkResolverWorker run: {1}' format: { (folder / (name , '-job.json')) fullName printString })
		       named: name
		       for: seconds.
	copies ensureDeleteAll.
	output exists
		ifTrue: [ aProject answer: (output readStreamDo: [ :stream | STONJSON fromStream: stream ]) clones: clones ]
		ifFalse: [ aProject problem: (self problemOf: run) ]
]

{ #category : 'running' }
BrkReadyCheck >> run: projects [
	"Each project gets its answer, or its problem."

	self prepareImagesFor: projects.
	self read: projects.
	self resolve: projects
]

{ #category : 'accessing' }
BrkReadyCheck >> seconds: anInteger [
	"The time limit for one project."

	seconds := anInteger
]

{ #category : 'initialization' }
BrkReadyCheck >> setStockImage: anImage folder: aFolder clones: anotherFolder [

	stockImage := anImage.
	folder := aFolder ensureCreateDirectory.
	clones := anotherFolder ensureCreateDirectory
]
