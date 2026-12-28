"
I work in a clean image of a Pharo that has the new version selection. The tool starts that image, loads my package in it, gives me one project, and never saves it. My package must therefore depend on nothing else of the tool.

The job is a JSON file, and I write my answer as one JSON file.

	BrkResolverWorker run: 'job.json'

The fields of the job are `repository`, `version`, `project`, `clones`, `marks` and `output`. `folder` and `groups` can be left out.
"
Class {
	#name : 'BrkResolverWorker',
	#superclass : 'Object',
	#instVars : [
		'job'
	],
	#category : 'BreakingChanges-Resolver',
	#package : 'BreakingChanges-Resolver'
}

{ #category : 'running' }
BrkResolverWorker class >> run: aFileName [

	| job |
	job := aFileName asFileReference readStreamDo: [ :stream | STONJSON fromStream: stream ].
	^ self new runJob: job
]

{ #category : 'private' }
BrkResolverWorker >> answerFor: aRepairedResolution [

	^ OrderedDictionary new
		  at: 'resolves' put: aRepairedResolution resolves;
		  at: 'resolvesOnceRepaired' put: aRepairedResolution resolvesOnceRepaired;
		  at: 'faults' put: (aRepairedResolution faults collect: [ :each |
			   each asJSON
				   at: 'left' put: (aRepairedResolution left includes: each);
				   yourself ]) asArray;
		  at: 'needs' put: aRepairedResolution needs;
		  at: 'pharo' put: (self heldByPharo: aRepairedResolution resolution);
		  yourself
]

{ #category : 'private' }
BrkResolverWorker >> descriptionOf: anError [

	| lines |
	lines := anError signalerContext stackTraceString lines.
	^ String lf join: { anError description } , (lines first: (lines size min: 6))
]

{ #category : 'private' }
BrkResolverWorker >> heldByPharo: aResolution [
	"The projects that this Pharo already has, but not in a version that the resolver can compare. It then refuses to load any other."

	| registry |
	registry := (self class environment at: #MetacelloProjectRegistry) registry.
	^ aResolution buildList keys sorted
		  collect: [ :name |
			  registry
				  registrationNamed: 'BaselineOf' , name
				  ifPresent: [ :registration |
					  {
						  name.
						  registration repositoryDescriptions first } ]
				  ifAbsent: [ nil ] ]
		  thenSelect: [ :each | each isNotNil and: [ (self namesVersion: each second) not ] ]
]

{ #category : 'private' }
BrkResolverWorker >> namesVersion: aDescription [
	"As `github://o/a:v1.0.0/src` does."

	| name |
	name := '/' split: aDescription.
	name := (name at: 4 ifAbsent: [ ^ false ]) copyAfter: $:.
	^ (self class environment at: #MetacelloSemanticVersionNumber) isSemanticVersion: name
]

{ #category : 'running' }
BrkResolverWorker >> resolve [
	"An error of the resolver itself is an answer too."

	| repaired |
	self useClones.
	repaired := BrkRepairedResolution root: self root project: (job at: 'project') source: self source.
	repaired groups: (job at: 'groups' ifAbsent: [ #(  ) ]).
	^ [
		  repaired run.
		  self answerFor: repaired ]
		  on: Error
		  do: [ :error | OrderedDictionary with: 'crash' -> (self descriptionOf: error) ]
]

{ #category : 'private' }
BrkResolverWorker >> root [
	"The folder is the one with the packages. A repository without the file `.project` needs it."

	^ (job at: 'repository') , ':' , (job at: 'version') , (job at: 'folder' ifPresent: [ :folder | '/' , folder ] ifAbsent: [ '' ])
]

{ #category : 'running' }
BrkResolverWorker >> runJob: aDictionary [
	"The file appears when it is complete."

	| output part answer |
	job := aDictionary.
	answer := BrkRepairedResolution isPossible
		          ifTrue: [ self resolve ]
		          ifFalse: [ { ('impossible' -> true) } asDictionary ].
	output := (job at: 'output') asFileReference.
	part := output withExtension: 'part'.
	part ensureDelete.
	part writeStreamDo: [ :stream |
		(STON jsonWriter on: stream)
			referencePolicy: #ignore;
			nextPut: answer ].
	part moveTo: output
]

{ #category : 'private' }
BrkResolverWorker >> source [

	^ BrkRepairedSource
		  on: (self class environment at: #MetacelloRepositorySource) new
		  clones: (BrkCloneFolder in: (job at: 'clones') asFileReference marks: (job at: 'marks') asFileReference)
]

{ #category : 'private' }
BrkResolverWorker >> useClones [
	"Iceberg finds there the clones that I bring up to date."

	self class environment at: #IceLibgitRepository ifPresent: [ :class |
		class shareRepositoriesBetweenImages: true.
		class sharedRepositoriesLocation: (job at: 'clones') asFileReference ]
]
