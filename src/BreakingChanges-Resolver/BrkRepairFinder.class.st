"
I turn the errors of one resolution into faults, and choose a repair for each of them. For each kind of error I have a method, which `rules` names. A kind that I do not know gets a `BrkNoRepair`: a person must decide.

	(BrkRepairFinder for: resolution source: source repairs: #(  )) faults
"
Class {
	#name : 'BrkRepairFinder',
	#superclass : 'Object',
	#instVars : [
		'resolution',
		'source',
		'repairs'
	],
	#category : 'BreakingChanges-Resolver',
	#package : 'BreakingChanges-Resolver'
}

{ #category : 'instance creation' }
BrkRepairFinder class >> for: aResolution source: aRepairedSource repairs: aCollection [

	^ self new setResolution: aResolution source: aRepairedSource repairs: aCollection
]

{ #category : 'making' }
BrkRepairFinder >> adviceFor: anError [

	(anError kind = #invalidReference and: [
		 (anError text includesSubstring: ' has no versions') and: [
			 self hasUnreadVersions: ((anError text copyAfter: $') copyUpTo: $') ] ]) ifTrue: [ ^ self unreadAdvice ].
	^ self advices at: anError kind ifAbsent: [ 'No rule knows this error. A person must decide.' ]
]

{ #category : 'rules' }
BrkRepairFinder >> adviceForGroup: aName of: aCandidate [

	| last |
	last := self lastVersionOf: aCandidate with: aName where: [ :each | true ].
	^ last
		  ifNil: [
			  'Do not ask for `{1}`: no version of {2} has it.' format: {
				  aName.
				  aCandidate project } ]
		  ifNotNil: [
			  'Do not ask for `{1}`: `{2}` of {3} does not have it, and `{4}` is the last one that does.' format: {
				  aName.
				  aCandidate version printString.
				  aCandidate project.
				  last printString } ]
]

{ #category : 'faults' }
BrkRepairFinder >> advices [
	"What a person must do about the other kinds."

	^ {
		  (#baselineFailure -> 'Repair the baseline: it does not run.').
		  (#missingBaseline -> 'Look at the name of the baseline and at its folder: Pharo does not find it in this version.').
		  (#missingVersion -> 'Ask for a version that this repository has.').
		  (#invalidReference -> 'Ask for a version, such as `v1.0.0`.').
		  (#unversionedReference -> 'Ask for a version, such as `v1.0.0`.').
		  (#missingGroup -> 'Ask for a group that this version has.').
		  (#projectConflict -> 'Ask for the project in one repository. Two projects of the same name cannot be loaded together.').
		  (#siblingConflict -> 'Ask for the projects of this repository in versions with the same first number.').
		  (#unknownProject -> 'Write the repository of this project in the baseline.').
		  (#repositoryFailure -> 'Ask for a repository that everybody can read.') } asDictionary
]

{ #category : 'making' }
BrkRepairFinder >> advise: aString for: aRequester [

	^ (self isUser: aRequester)
		  ifTrue: [ BrkNoRepair in: '' at: nil advice: aString ]
		  ifFalse: [ BrkNoRepair in: aRequester repository at: aRequester version printString advice: aString ]
]

{ #category : 'rules' }
BrkRepairFinder >> askOneMajor: anError in: aRequirement [
	"All must ask for the same first number: the highest one, which somebody needs. When a line asks what I wrote there myself, that line follows the others. A first number that no version has counts for nobody."

	| repository majors asking possible others top target |
	repository := aRequirement repository.
	majors := (self versionsOf: repository) collect: [ :each | each major ] as: Set.
	asking := self requirementsAbout: repository.
	possible := asking select: [ :each | majors includes: each minimum major ].
	others := possible reject: [ :each | self isFollower: each ].
	top := ((others ifEmpty: [ possible ]) collect: [ :each | each minimum major ]) max.
	target := self newestReleaseOf: repository major: top.
	^ asking select: [ :each | each minimum major ~= top and: [ (self isUser: each from) not ] ] thenCollect: [ :each |
		  (self
			   fault: anError
			   of: each from
			   texts: (self textsOf: each)
			   repair: (self repairLineOf: each for: target))
			  note: (self noteFor: each);
			  yourself ]
]

{ #category : 'reading' }
BrkRepairFinder >> atBranch: aName of: aRepository [

	^ (self class environment at: #MetacelloDevVersion) description: aRepository , ':' , aName
]

{ #category : 'private' }
BrkRepairFinder >> beginningsOf: aDescription [
	"The address without its version, and with what can follow it."

	| name |
	name := (source nameIn: aDescription) ifNil: [ ^ #(  ) ].
	^ #( ':' '/' '''' ) collect: [ :each | { ('''github://' , name , each) } ]
]

{ #category : 'versions' }
BrkRepairFinder >> branchIn: aDescription [

	^ (self refIn: aDescription) ifNil: [ source defaultBranchOf: aDescription ]
]

{ #category : 'making' }
BrkRepairFinder >> branchOf: aCandidate has: aBlock ifNot: anotherBlock [
	"Often the repair is already made, and only not published. That counts when the version is the newest one, and when the branch goes on from it. When I tried the branch and the fault is still there, the branch does not have the repair."

	| branch text |
	(self newestReleaseOf: aCandidate repository ifNone: [ ^ anotherBlock value ]) = aCandidate version ifFalse: [
		^ anotherBlock value ].
	(repairs anySatisfy: [ :each | each publishesBranchOf: aCandidate repository at: aCandidate version printString ]) ifTrue: [
		^ anotherBlock value ].
	branch := source defaultBranchOf: aCandidate repository.
	(source does: branch of: aCandidate repository follow: aCandidate version) ifFalse: [ ^ anotherBlock value ].
	text := self
		        textOf: aCandidate project
		        in: aCandidate repository
		        at: (self atBranch: branch of: aCandidate repository)
		        ifNone: [ ^ anotherBlock value ].
	^ (aBlock value: text)
		  ifTrue: [ BrkVersionOfBranch in: aCandidate repository at: aCandidate version printString from: branch ]
		  ifFalse: [ anotherBlock value ]
]

{ #category : 'reading' }
BrkRepairFinder >> does: aCandidate name: aName [

	^ self doesVersion: aCandidate version of: aCandidate name: aName
]

{ #category : 'reading' }
BrkRepairFinder >> doesVersion: aVersion of: aCandidate name: aName [

	^ self
		  text: (self
			   textOf: aCandidate project
			   in: aCandidate repository
			   at: aVersion
			   ifNone: [ ^ false ])
		  names: aName
]

{ #category : 'rules' }
BrkRepairFinder >> explain: aFault group: aName of: aCandidate lastIn: aVersion [
	"Say which version removed the group, and where it was."

	| remover |
	remover := (self releasesAmong: ((self versionsOf: aCandidate repository) select: [ :each | each > aVersion ])) min.
	aFault
		note:
			('`{1}` of {2} removed the group `{3}`, which `{4}` has. A version that removes a group must have a new first number: until then, the resolver gives it to all who ask for `v{5}`.'
				 format: {
					 remover printString.
					 aCandidate project.
					 aName.
					 aVersion printString.
					 aCandidate version major });
		addPlace: ((self placeOf: aCandidate texts: (self textsOfGroup: aName) does: 'declared the group')
			 at: 'version' put: aVersion printString;
			 at: 'read' put: aVersion printString;
			 yourself)
]

{ #category : 'making' }
BrkRepairFinder >> fault: anError of: aRequester texts: aCollection repair: aRepair [

	| fault |
	fault := BrkFault kind: anError kind text: (resolution shortDescriptionOf: anError).
	fault repair: aRepair.
	(self isUser: aRequester) ifTrue: [ ^ fault ].
	aRepair project ifNil: [ aRepair repository = aRequester repository ifTrue: [ aRepair project: aRequester project ] ].
	^ fault
		  chain: aRequester chainLine;
		  addPlace: (self placeOf: aRequester texts: aCollection does: 'asks for it');
		  yourself
]

{ #category : 'faults' }
BrkRepairFinder >> faults [
	"In an order that does not depend on the walk of the resolver."

	| faults |
	faults := OrderedDictionary new.
	resolution errors do: [ :error | (self faultsOf: error) do: [ :each | faults at: each key ifAbsentPut: [ each ] ] ].
	^ faults values asArray sorted: [ :one :other | one key <= other key ]
]

{ #category : 'faults' }
BrkRepairFinder >> faultsOf: anError [

	| rule requirement |
	requirement := resolution requirements detect: [ :each | each findings identityIncludes: anError ] ifNone: [ nil ].
	rule := self rules at: anError kind ifAbsent: [ #undecided:in: ].
	^ self perform: rule with: anError with: requirement
]

{ #category : 'rules' }
BrkRepairFinder >> giveBack: aName to: aCandidate from: aVersion [
	"The next version has all that the newest one has, and the group with what is still there of it."

	| definitions members |
	definitions := source definitionsOf: aCandidate project in: aCandidate repository at: aVersion.
	members := (self membersOf: aName in: definitions) select: [ :each | self does: aCandidate name: each ].
	^ BrkGroupRepair
		  in: aCandidate repository
		  at: aCandidate version printString
		  group: aName
		  with: members
		  lastWith: aVersion printString
		  newVersion: (self versionAfter: aCandidate version)
]

{ #category : 'rules' }
BrkRepairFinder >> giveBaseline: anError in: aRequirement [

	| subject asking |
	subject := resolution subjectOf: anError.
	(self isUser: subject) ifTrue: [ ^ self undecided: anError in: aRequirement ].
	asking := (self requirementsAbout: subject repository) select: [ :each |
		          (self projectOf: each asked) = subject project and: [ (self isUser: each from) not ] ].
	asking ifEmpty: [ ^ self undecided: anError in: aRequirement ].
	^ asking collect: [ :each |
		  self
			  fault: anError
			  of: each from
			  texts: (self textsOf: each)
			  repair: (self branchOf: subject has: [ :text | true ] ifNot: [
				   self
					   advise: ('Ask for a baseline that this repository has. It has no `BaselineOf{1}`.' format: { subject project })
					   for: each from ]) ]
]

{ #category : 'rules' }
BrkRepairFinder >> giveGroup: anError in: aRequirement [
	"Either the baseline names something that it does not declare, or somebody asks for a group that this version does not have. Who asks for another first number did not choose this version: that is a conflict, and it has a fault of its own."

	| subject group asking |
	subject := resolution subjectOf: anError.
	group := self groupIn: anError text.
	(self isUser: subject) ifTrue: [ ^ self undecided: anError in: aRequirement ].
	asking := (self requirementsAbout: subject repository) select: [ :each |
		          (self projectOf: each asked) = subject project and: [ each asked loads includes: group ] ].
	(asking isEmpty or: [ self does: subject name: group ]) ifTrue: [
		^ { (self
			   fault: anError
			   of: subject
			   texts: (self textsOfGroup: group)
			   repair: (self
				    branchOf: subject
				    has: [ :text | (self text: text names: group) not ]
				    ifNot: [ self advise: ('Declare `{1}`, or remove this name.' format: { group }) for: subject ])) } ].
	^ asking select: [ :each | each minimum major = subject version major ] thenCollect: [ :each |
		  self
			  giveGroup: group
			  of: subject
			  to: each
			  for: anError ]
]

{ #category : 'rules' }
BrkRepairFinder >> giveGroup: aName of: aCandidate to: aRequirement for: anError [
	"An older version with the same first number says that the group was removed. Else a newer first number can have it."

	| before fault |
	before := self
		          lastVersionOf: aCandidate
		          with: aName
		          where: [ :each | each major = aCandidate version major and: [ each < aCandidate version ] ].
	before ifNil: [
		(self nextReleaseOf: aCandidate with: aName) ifNotNil: [ :next |
			^ self
				  fault: anError
				  of: aRequirement from
				  texts: (self textsOf: aRequirement)
				  repair: (self repairLineOf: aRequirement for: next) beNeeded ] ].
	fault := self
		         fault: anError
		         of: aRequirement from
		         texts: (self textsOf: aRequirement forGroup: aName)
		         repair: (self branchOf: aCandidate has: [ :text | self text: text names: aName ] ifNot: [
			          before
				          ifNil: [ self advise: (self adviceForGroup: aName of: aCandidate) for: aRequirement from ]
				          ifNotNil: [ self giveBack: aName to: aCandidate from: before ] ]).
	before ifNotNil: [
		self
			explain: fault
			group: aName
			of: aCandidate
			lastIn: before ].
	^ fault
]

{ #category : 'reading' }
BrkRepairFinder >> groupIn: aString [
	"The resolver has two texts for a name that a baseline does not declare."

	^ (aString beginsWith: 'Name not found: ')
		  ifTrue: [ (aString allButFirst: 'Name not found: ' size) copyUpTo: Character space ]
		  ifFalse: [ (aString copyAfter: $') copyUpTo: $' ]
]

{ #category : 'testing' }
BrkRepairFinder >> hasUnreadVersions: aDescription [
	"Pharo does not read all the repositories. It never reads the one of Iceberg, because Iceberg is what reads them."

	^ (source nameIn: aDescription) ifNil: [ false ] ifNotNil: [ :name | source hasVersions: name ]
]

{ #category : 'testing' }
BrkRepairFinder >> isFollower: aRequirement [
	"Whether one of my repairs wrote what this baseline asks, and could have written another version."

	^ (self repairOf: aRequirement) ifNil: [ false ] ifNotNil: [ :repair | repair isNeeded not ]
]

{ #category : 'testing' }
BrkRepairFinder >> isUser: aRequester [
	"The caller asked for the root. No baseline did."

	^ aRequester chainDisplayNames isEmpty
]

{ #category : 'testing' }
BrkRepairFinder >> isVersion: aVersion [
	"A branch is no version."

	^ aVersion isKindOf: (self class environment at: #MetacelloSemanticVersionNumber)
]

{ #category : 'versions' }
BrkRepairFinder >> lastVersionOf: aCandidate with: aGroupName where: aBlock [
	"The last version whose baseline names the group, or nil. All spellings count here, the usual one first."

	^ (((self versionsOf: aCandidate repository) select: aBlock) sorted: [ :one :other |
		   one = other
			   ifTrue: [ one isCanonical ]
			   ifFalse: [ one > other ] ]) detect: [ :each | self doesVersion: each of: aCandidate name: aGroupName ] ifNone: [ nil ]
]

{ #category : 'versions' }
BrkRepairFinder >> majorIn: aDescription [

	| digits |
	digits := (self refIn: aDescription) ifNil: [ ^ nil ].
	digits := (digits beginsWith: 'v')
		          ifTrue: [ digits allButFirst ]
		          ifFalse: [ digits ].
	digits := digits copyUpTo: $..
	^ (digits isNotEmpty and: [ digits allSatisfy: [ :each | each isDigit ] ]) ifTrue: [ digits asInteger ]
]

{ #category : 'reading' }
BrkRepairFinder >> membersOf: aGroupName in: someDefinitions [
	"What the baseline puts in the group. It can do so in several places, and I read only the names that it writes."

	| members |
	members := Set new.
	someDefinitions select: [ :each | each isMethodDefinition ] thenDo: [ :definition |
		(OCParser parseFaultyMethod: definition source) allChildren
			select: [ :each | self puts: each inGroup: aGroupName ]
			thenDo: [ :each |
				| value |
				value := each arguments second value.
				value isString
					ifTrue: [ members add: value asString ]
					ifFalse: [ members addAll: (value collect: [ :name | name asString ]) ] ] ].
	^ members asArray sorted
]

{ #category : 'private' }
BrkRepairFinder >> nameOfVersion: aVersion [
	"What Git calls it: a tag or a branch."

	^ (self isVersion: aVersion)
		  ifTrue: [ aVersion printString ]
		  ifFalse: [ (self refIn: aVersion description) ifNil: [ source defaultBranchOf: aVersion description ] ]
]

{ #category : 'rules' }
BrkRepairFinder >> nameVersion: anError in: aRequirement [
	"The baseline asks for a branch, for nothing, or for a version that is not there."

	| asker written repository hasNone repair |
	(aRequirement isNil or: [ self isUser: aRequirement from ]) ifTrue: [ ^ self undecided: anError in: aRequirement ].
	asker := aRequirement from.
	aRequirement asked repositoryDescriptions size = 1 ifFalse: [
		^ { (self
			   fault: anError
			   of: asker
			   texts: (self textsOf: aRequirement)
			   repair: (self advise: 'Ask for this project in one repository, with a version.' for: asker)) } ].
	written := aRequirement asked repositoryDescriptions first.
	(source nameIn: written) ifNil: [
		^ { (self
			   fault: anError
			   of: asker
			   texts: (self textsOf: aRequirement)
			   repair: (self advise: 'Ask for a Git repository that has versions.' for: asker)) } ].
	repository := source repositoryUrlOf: written.
	hasNone := (self versionsOf: repository) isEmpty.
	(hasNone and: [ self hasUnreadVersions: written ]) ifTrue: [
		^ { (self
			   fault: anError
			   of: asker
			   texts: (self textsOf: aRequirement)
			   repair: (self advise: self unreadAdvice for: asker)) } ].
	repair := hasNone
		          ifTrue: [ BrkFirstVersion in: repository from: (self branchIn: written) ]
		          ifFalse: [
		          self
			          repairLineOf: aRequirement
			          for: (self versionFor: written project: (self projectOf: aRequirement asked) in: repository) ].
	^ { ((self
		    fault: anError
		    of: asker
		    texts: (self textsOf: aRequirement)
		    repair: repair)
		   note: (self noteFor: aRequirement);
		   yourself) }
]

{ #category : 'versions' }
BrkRepairFinder >> newestReleaseOf: aRepository ifNone: aBlock [

	^ (self releasesOf: aRepository) ifEmpty: aBlock ifNotEmpty: [ :releases | releases max ]
]

{ #category : 'versions' }
BrkRepairFinder >> newestReleaseOf: aRepository major: anInteger [
	"The one that the resolver takes for this first number. At least one version has it."

	^ (self releasesAmong: ((self versionsOf: aRepository) select: [ :each | each major = anInteger ])) max
]

{ #category : 'versions' }
BrkRepairFinder >> nextReleaseOf: aCandidate with: aGroupName [
	"The version that the resolver takes for the next first number whose newest version has the group, or nil. The next one, and not the last one, asks for the fewest changes."

	| majors |
	majors := (self versionsToNameOf: aCandidate repository) collect: [ :each | each major ] as: Set.
	(majors asArray sorted select: [ :each | each > aCandidate version major ]) do: [ :each |
		| newest |
		newest := self newestReleaseOf: aCandidate repository major: each.
		(self doesVersion: newest of: aCandidate name: aGroupName) ifTrue: [ ^ newest ] ].
	^ nil
]

{ #category : 'making' }
BrkRepairFinder >> noteFor: aRequirement [
	"A version with a new first number is not given to who asks for the old one, but it can already be right."

	| asker written newest text |
	asker := aRequirement from.
	newest := self newestReleaseOf: asker repository ifNone: [ ^ nil ].
	(self isVersion: asker version) ifFalse: [ ^ nil ].
	newest major > asker version major ifFalse: [ ^ nil ].
	written := self publishedDescriptionIn: aRequirement.
	text := self
		        textOf: asker project
		        in: asker repository
		        at: newest
		        ifNone: [ ^ nil ].
	^ (self text: text asksVersionOf: aRequirement insteadOf: written) ifTrue: [
		  '`{1}` of {2} does not have this fault any more.' format: {
			  newest printString.
			  asker project } ]
]

{ #category : 'making' }
BrkRepairFinder >> placeOf: aCandidate texts: aCollection does: aString [

	| read |
	read := source versionToRead: aCandidate version of: aCandidate repository.
	^ OrderedDictionary new
		  at: 'repository' put: aCandidate repository;
		  at: 'version' put: aCandidate version printString;
		  at: 'project' put: aCandidate project;
		  at: 'read' put: (self nameOfVersion: read);
		  at: 'texts' put: aCollection asArray;
		  at: 'does' put: aString;
		  yourself
]

{ #category : 'private' }
BrkRepairFinder >> projectOf: aProjectSpec [

	^ aProjectSpec className allButFirst: 'BaselineOf' size
]

{ #category : 'private' }
BrkRepairFinder >> publishedDescriptionIn: aRequirement [
	"What the author wrote. The resolver read what I wrote instead."

	^ (self repairOf: aRequirement) ifNil: [ aRequirement asked repositoryDescriptions first ] ifNotNil: [ :repair | repair from ]
]

{ #category : 'reading' }
BrkRepairFinder >> puts: aNode inGroup: aGroupName [

	^ aNode isMessage and: [
		  aNode selector = #group:with: and: [
			  (aNode arguments allSatisfy: [ :each | each isLiteralNode ]) and: [ aNode arguments first value asString = aGroupName ] ] ]
]

{ #category : 'versions' }
BrkRepairFinder >> refIn: aDescription [
	"What is written after the name of the repository, or nil."

	| name |
	name := ('/' split: (aDescription allButFirst: 'github://' size)) second.
	^ (name includes: $:) ifTrue: [ name copyAfter: $: ]
]

{ #category : 'versions' }
BrkRepairFinder >> releasesAmong: versions [
	"Those with the usual spelling, when there are some: `10062019` is a number too. A version such as `v2.0.0-beta` counts when there is no other: a baseline can name it."

	| releases usual |
	releases := versions reject: [ :each | each isPrerelease ].
	releases ifEmpty: [ ^ versions ].
	usual := releases select: [ :each | each isCanonical ].
	^ usual ifEmpty: [ releases ]
]

{ #category : 'versions' }
BrkRepairFinder >> releasesOf: aRepository [

	^ self releasesAmong: (self versionsOf: aRepository)
]

{ #category : 'making' }
BrkRepairFinder >> repairLineOf: aRequirement for: aVersion [
	"The description keeps its folder: Pharo 13 needs it."

	| asker written |
	asker := aRequirement from.
	written := self publishedDescriptionIn: aRequirement.
	^ self branchOf: asker has: [ :text | self text: text asksVersionOf: aRequirement insteadOf: written ] ifNot: [
		  BrkLineRepair
			  in: asker repository
			  at: asker version printString
			  from: written
			  to: (source description: written withVersion: aVersion string) ]
]

{ #category : 'private' }
BrkRepairFinder >> repairOf: aRequirement [

	| asker written |
	asker := aRequirement from.
	(self isUser: asker) ifTrue: [ ^ nil ].
	written := aRequirement asked repositoryDescriptions ifEmpty: [ ^ nil ] ifNotEmpty: [ :descriptions | descriptions first ].
	^ repairs detect: [ :each | each wrote: written in: asker repository at: asker version printString ] ifNone: [ nil ]
]

{ #category : 'private' }
BrkRepairFinder >> requirementsAbout: aRepository [
	"What the selected versions ask of this repository."

	| asking current |
	asking := resolution requirements select: [ :each | each repository = aRepository and: [ each minimum isNotNil ] ].
	current := asking reject: [ :each | resolution isSuperseded: each ].
	^ current ifEmpty: [ asking ]
]

{ #category : 'faults' }
BrkRepairFinder >> rules [
	"The method for each kind of error that has a rule of its own."

	^ {
		  (#unversionedReference -> #nameVersion:in:).
		  (#invalidReference -> #nameVersion:in:).
		  (#missingVersion -> #nameVersion:in:).
		  (#majorConflict -> #askOneMajor:in:).
		  (#missingGroup -> #giveGroup:in:).
		  (#missingBaseline -> #giveBaseline:in:).
		  (#baselineFailure -> #showFailure:in:) } asDictionary
]

{ #category : 'versions' }
BrkRepairFinder >> selectedMajorOf: aProjectName [

	^ resolution buildList
		  at: aProjectName
		  ifPresent: [ :selected | (self isVersion: selected version) ifTrue: [ selected version major ] ]
		  ifAbsent: [ nil ]
]

{ #category : 'initialization' }
BrkRepairFinder >> setResolution: aResolution source: aRepairedSource repairs: aCollection [

	resolution := aResolution.
	source := aRepairedSource.
	repairs := aCollection
]

{ #category : 'rules' }
BrkRepairFinder >> showFailure: anError in: aRequirement [
	"The baseline is run, and an error stops it. The text of the error often names something that the baseline has."

	| subject fault |
	subject := resolution subjectOf: anError.
	fault := self
		         fault: anError
		         of: subject
		         texts: (self textsNamedIn: anError text)
		         repair: (self advise: (self adviceFor: anError) for: subject).
	fault places do: [ :each | each at: 'does' put: 'does not run' ].
	^ { fault }
]

{ #category : 'reading' }
BrkRepairFinder >> text: aString asksVersionOf: aRequirement insteadOf: aDescription [
	"Whether the baseline no longer has this line, and names a version wherever it names the repository. When the first number was wrong, it must be another one."

	| name |
	(aString includesSubstring: aDescription printString) ifTrue: [ ^ false ].
	name := '/' , (source nameIn: aDescription) asLowercase.
	^ (self textsAfter: name in: aString asLowercase) allSatisfy: [ :rest |
		  (rest beginsWith: ':v') and: [
			  (rest at: 3 ifAbsent: [ $- ]) isDigit and: [
				  aRequirement minimum isNil or: [ ((rest allButFirst: 2) beginsWith: aRequirement minimum major printString , '.') not ] ] ] ]
]

{ #category : 'reading' }
BrkRepairFinder >> text: aString names: aName [

	^ (aString includesSubstring: aName printString) or: [ aString includesSubstring: '#' , aName ]
]

{ #category : 'reading' }
BrkRepairFinder >> textOf: aProjectName in: aRepository at: aVersion ifNone: aBlock [
	"All the methods of the baseline, as published."

	| definitions |
	definitions := source definitionsOf: aProjectName in: aRepository at: aVersion.
	definitions ifNil: [ ^ aBlock value ].
	^ String lf join: (definitions select: [ :each | each isMethodDefinition ] thenCollect: [ :each | each source ])
]

{ #category : 'reading' }
BrkRepairFinder >> textsAfter: aName in: aString [
	"What follows each place that has this name, and not a longer one."

	| texts index |
	texts := OrderedCollection new.
	index := 0.
	[ (index := aString findString: aName startingAt: index + 1) > 0 ] whileTrue: [
		| rest |
		rest := aString allButFirst: index + aName size - 1.
		(rest isNotEmpty and: [ rest first isAlphaNumeric or: [ '-_.' includes: rest first ] ]) ifFalse: [
			texts add: (rest first: (rest size min: 20)) ] ].
	^ texts
]

{ #category : 'private' }
BrkRepairFinder >> textsNamedIn: aString [
	"`Undeclared variable named X in y` and `#x:y: is not yet implemented` say what to look for. In the code, something comes after each colon."

	^ #( 'named ([A-Za-z]\w*)' '#([A-Za-z]\w*\:?)' )
		  collect: [ :each |
			  | regex |
			  regex := each asRegex.
			  (regex search: aString)
				  ifTrue: [ { (regex subexpression: 2) } ]
				  ifFalse: [ #(  ) ] ]
		  thenReject: [ :each | each isEmpty ]
]

{ #category : 'private' }
BrkRepairFinder >> textsOf: aRequirement [
	"The address can be put together from pieces, as in `'github://o/a:{1}' format: { version }`."

	| written |
	aRequirement ifNil: [ ^ #(  ) ].
	aRequirement asked repositoryDescriptions ifEmpty: [ ^ self textsOfProject: (self projectOf: aRequirement asked) ].
	written := self publishedDescriptionIn: aRequirement.
	^ { { written printString } } , (self beginningsOf: written) , (self textsOfProject: (self projectOf: aRequirement asked))
]

{ #category : 'private' }
BrkRepairFinder >> textsOf: aRequirement forGroup: aName [
	"The line that asks for the group often names the project too. When it does not, the one of the project is near."

	| project |
	project := self projectOf: aRequirement asked.
	^ {
		  {
			  aName printString.
			  'github://' }.
		  {
			  aName printString.
			  'loads:' }.
		  {
			  aName printString.
			  project printString } } , (self textsOfProject: project)
]

{ #category : 'private' }
BrkRepairFinder >> textsOfGroup: aName [

	^ {
		  { ('group: ' , aName printString) }.
		  { aName printString }.
		  { ('#' , aName) } }
]

{ #category : 'private' }
BrkRepairFinder >> textsOfProject: aName [

	^ {
		  { ('baseline: ' , aName printString) }.
		  { ('project: ' , aName printString) }.
		  { aName printString } }
]

{ #category : 'rules' }
BrkRepairFinder >> undecided: anError in: aRequirement [

	| subject |
	subject := aRequirement ifNil: [ resolution subjectOf: anError ] ifNotNil: [ aRequirement from ].
	^ { (self
		   fault: anError
		   of: subject
		   texts: (self textsOf: aRequirement)
		   repair:
		   (self advise: (self adviceFor: anError) for: subject)) }
]

{ #category : 'making' }
BrkRepairFinder >> unreadAdvice [

	^ 'The repository has versions, but this Pharo does not read them. The repair is in Pharo, or this project is not needed here.'
]

{ #category : 'versions' }
BrkRepairFinder >> versionAfter: aVersion [

	^ 'v{1}.{2}.{3}' format: {
		  aVersion major.
		  aVersion minor.
		  (aVersion patch + 1) }
]

{ #category : 'versions' }
BrkRepairFinder >> versionFor: aDescription project: aProjectName in: aRepository [
	"The newest version with the first number that the baseline seems to want: the one that it writes, as in `3.5.x`, or the one that the others use, or the last one."

	| versions wanted |
	versions := self versionsToNameOf: aRepository.
	wanted := {
		          (self majorIn: aDescription).
		          (self selectedMajorOf: aProjectName) }
		          detect: [ :major | versions anySatisfy: [ :each | each major = major ] ]
		          ifNone: [ (self releasesAmong: versions) max major ].
	^ self newestReleaseOf: aRepository major: wanted
]

{ #category : 'versions' }
BrkRepairFinder >> versionsOf: aRepository [
	"All that the resolver knows as a number."

	| numbers |
	numbers := self class environment at: #MetacelloSemanticVersionNumber.
	^ (source versionsOf: aRepository ifFail: [ :text | ^ #(  ) ])
		  select: [ :each | numbers isSemanticVersion: each name ]
		  thenCollect: [ :each | numbers fromVersionString: each name ]
]

{ #category : 'versions' }
BrkRepairFinder >> versionsToNameOf: aRepository [
	"Those that a repair can write. The resolver of Pharo fails when a baseline asks for `v2.0.0-beta` and the repository has only releases with other first numbers."

	| versions |
	versions := self versionsOf: aRepository.
	^ (versions reject: [ :each | each isPrerelease ]) ifEmpty: [ versions ]
]
