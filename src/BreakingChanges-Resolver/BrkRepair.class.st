"
I am a change that lets a project resolve. `repository` is the one to change, as `github://owner/name`, and `version` is the one that has the fault.

Each subclass knows how to do as if it was made. A `BrkRepairedSource` asks me for that, and the resolver then says if the change is enough.
"
Class {
	#name : 'BrkRepair',
	#superclass : 'Object',
	#instVars : [
		'repository',
		'version',
		'project'
	],
	#category : 'BreakingChanges-Resolver',
	#package : 'BreakingChanges-Resolver'
}

{ #category : 'comparing' }
BrkRepair >> = anObject [

	^ self species = anObject species and: [
		  repository = anObject repository and: [ version = anObject version and: [ self text = anObject text ] ] ]
]

{ #category : 'trying' }
BrkRepair >> amend: aBaselineDefinitions of: aRepository at: aVersion [
	"The baseline of this version once I am made."

	^ aBaselineDefinitions
]

{ #category : 'converting' }
BrkRepair >> asJSON [

	^ OrderedDictionary new
		  at: 'repository' put: repository;
		  at: 'version' put: version;
		  at: 'project' put: project;
		  at: 'text' put: self text;
		  at: 'tried' put: self canBeTried;
		  yourself
]

{ #category : 'initialization' }
BrkRepair >> beNeeded [
	"Only a repair that writes a version can write another one."

	^ self
]

{ #category : 'private' }
BrkRepair >> branch: aName [
	"What the resolver reads at the end of a branch."

	^ (self class environment at: #MetacelloDevVersion) description: repository , ':' , aName
]

{ #category : 'testing' }
BrkRepair >> canBeTried [
	"Whether I know how to do as if I was made."

	^ true
]

{ #category : 'testing' }
BrkRepair >> changes: aRepository at: aVersion [
	"Whether the baseline of this version is the one that I change."

	^ aRepository = repository and: [ aVersion printString = version ]
]

{ #category : 'testing' }
BrkRepair >> changesAnyOf: aCollection [
	"Whether the resolver read what I change. The pairs are a repository and the name of a version."

	^ aCollection includes: {
		  repository.
		  version }
]

{ #category : 'testing' }
BrkRepair >> changesSameAs: aRepair [
	"Whether both cannot be made. A fault has at most one repair of each kind."

	^ self class = aRepair class and: [ repository = aRepair repository and: [ version = aRepair version ] ]
]

{ #category : 'private' }
BrkRepair >> definition: aDefinition withSource: aString [

	^ MCMethodDefinition
		  className: aDefinition className
		  classIsMeta: aDefinition classIsMeta
		  selector: aDefinition selector
		  category: aDefinition category
		  timeStamp: ''
		  source: aString
]

{ #category : 'comparing' }
BrkRepair >> hash [

	^ repository hash bitXor: self text hash
]

{ #category : 'testing' }
BrkRepair >> isNeeded [
	"Whether no other version can be written in my place."

	^ false
]

{ #category : 'private' }
BrkRepair >> planned: aName in: versions [
	"The versions, and one more that is not published. The resolver asks each one for its name and its date."

	^ versions copyWith: ((self class environment at: #MetacelloProjectVersion) name: aName)
]

{ #category : 'printing' }
BrkRepair >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: repository;
		nextPutAll: ' ';
		print: version;
		nextPutAll: ' ';
		nextPutAll: self text;
		nextPut: $)
]

{ #category : 'accessing' }
BrkRepair >> project [
	"The name of the baseline to change, or nil when the change is not in a baseline."

	^ project
]

{ #category : 'accessing' }
BrkRepair >> project: aName [

	project := aName
]

{ #category : 'testing' }
BrkRepair >> publishesBranchOf: aRepository at: aVersionName [

	^ false
]

{ #category : 'accessing' }
BrkRepair >> repository [

	^ repository
]

{ #category : 'initialization' }
BrkRepair >> setRepository: aRepository version: aVersion [

	repository := aRepository.
	version := aVersion
]

{ #category : 'accessing' }
BrkRepair >> text [
	"What the author of the repository must do."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
BrkRepair >> version [
	"The version that has the fault, or nil when the repository has no version."

	^ version
]

{ #category : 'trying' }
BrkRepair >> versionToRead: aVersion of: aRepository [
	"Where the baseline of this version comes from once I am made."

	^ aVersion
]

{ #category : 'trying' }
BrkRepair >> versionsWithMine: versions of: aRepository [
	"The versions of the repository once I am made."

	^ versions
]

{ #category : 'testing' }
BrkRepair >> wrote: aDescription in: aRepository at: aVersionName [
	"Whether this text of a baseline comes from me."

	^ false
]
