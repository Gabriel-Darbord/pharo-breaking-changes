"
I say whether one project is ready for the new version selection of Metacello. When it is not, I give each cause with its line, and what repairs it.

	(BrkReadyProjectPage for: project) contents
"
Class {
	#name : 'BrkReadyProjectPage',
	#superclass : 'BrkReadyPage',
	#instVars : [
		'project'
	],
	#category : 'BreakingChanges-Ready',
	#package : 'BreakingChanges',
	#tag : 'Ready'
}

{ #category : 'instance creation' }
BrkReadyProjectPage class >> for: aReadyProject [

	^ self new setProject: aReadyProject
]

{ #category : 'writing' }
BrkReadyProjectPage >> answer [

	^ {
		  (#ready -> 'It is ready: the new version selection resolves it.').
		  (#repairable -> ('It is not ready, for {1}. It resolves once the repairs below are made.' format:
			    { (self plural: project faults size of: 'reason') })).
		  (#undecided -> ('It is not ready, for {1}. A person must decide about at least one of them.' format:
			    { (self plural: project faults size of: 'reason') })).
		  (#unversioned -> 'It has no version, so no baseline can ask for it.').
		  (#unknown -> ('I cannot say. ' , (project problem ifNil: [ '' ]))) } asDictionary at: project state
]

{ #category : 'accessing' }
BrkReadyProjectPage >> fileName [

	^ 'ready.md'
]

{ #category : 'initialization' }
BrkReadyProjectPage >> setProject: aReadyProject [

	project := aReadyProject
]

{ #category : 'writing' }
BrkReadyProjectPage >> writeContents [

	self title: project label level: 1.
	self line: self answer.
	project faults ifNotEmpty: [
		self title: 'Causes' level: 2.
		project faults do: [ :each | self writeFault: each ] ].
	self writeHeldByPharo
]

{ #category : 'writing' }
BrkReadyProjectPage >> writeFault: aFault [

	self line: '- ' , aFault text , '.'.
	aFault chain ifNotNil: [ :chain | self line: '  - Found by this way: ' , chain , '.' ].
	self writeLines: aFault lines indent: 2.
	aFault note ifNotNil: [ :note | self line: '  - ' , note ].
	aFault repairs do: [ :each |
		self line: ('  - **{1}{2}:** {3}' format: {
			 (each isTried
				  ifTrue: [ 'Repair' ]
				  ifFalse: [ 'To decide' ]).
			 (each place ifEmpty: [ '' ] ifNotEmpty: [ :place | ' in ' , place ]).
			 each text }) ]
]

{ #category : 'writing' }
BrkReadyProjectPage >> writeHeldByPharo [

	project heldByPharo ifEmpty: [ ^ self ].
	self title: 'What Pharo itself holds' level: 2.
	self line: 'This Pharo already has these projects, but at no version. The new version selection'.
	self line: 'then refuses to load a version of them. Their repairs are in Pharo, not in this project.'.
	self line: ''.
	project heldByPharo do: [ :each |
		self line: ('- {1}, from {2}' format: {
			 each first.
			 (self quoted: each second) }) ]
]
