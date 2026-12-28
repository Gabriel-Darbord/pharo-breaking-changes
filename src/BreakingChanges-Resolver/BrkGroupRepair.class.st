"
I give back a group of a baseline that a version removed. The resolver takes the newest version, so I must be a version after all the others.

I change the newest baseline as the author would: it keeps all that it has, and gets the group with `members`. So two groups that no version has together can both come back. `lastWith` is the last version that has the group.

	BrkGroupRepair
		in: 'github://o/a'
		at: 'v1.6.2'
		group: 'Tools'
		with: #( 'A-Tools' )
		lastWith: 'v1.6.1'
		newVersion: 'v1.6.3'
"
Class {
	#name : 'BrkGroupRepair',
	#superclass : 'BrkRepair',
	#instVars : [
		'group',
		'lastWith',
		'newVersion',
		'members'
	],
	#category : 'BreakingChanges-Resolver',
	#package : 'BreakingChanges-Resolver'
}

{ #category : 'instance creation' }
BrkGroupRepair class >> in: aRepository at: aVersion group: aName with: names lastWith: anOldVersion newVersion: aNewVersion [

	^ self new
		  setRepository: aRepository version: aVersion;
		  setGroup: aName
		  members: names
		  lastWith: anOldVersion
		  newVersion: aNewVersion;
		  yourself
]

{ #category : 'trying' }
BrkGroupRepair >> amend: aBaselineDefinitions of: aRepository at: aVersion [

	(self changes: aRepository at: aVersion) ifFalse: [ ^ aBaselineDefinitions ].
	^ aBaselineDefinitions class
		  definitions: (aBaselineDefinitions definitions collect: [ :each | self withGroupIn: each ])
		  repository: aBaselineDefinitions repositoryDescription
]

{ #category : 'initialization' }
BrkGroupRepair >> setGroup: aName members: names lastWith: anOldVersion newVersion: aNewVersion [

	group := aName.
	members := names.
	lastWith := anOldVersion.
	newVersion := aNewVersion
]

{ #category : 'accessing' }
BrkGroupRepair >> text [

	^ 'Publish `{1}` with the group `{2}`, as `{3}` has it.' format: {
		  newVersion.
		  group.
		  lastWith }
]

{ #category : 'private' }
BrkGroupRepair >> withGroupIn: aDefinition [
	"Metacello runs one method, the one with the pragma. The group comes first in it, because the method can end with an answer."

	| method source line |
	aDefinition isMethodDefinition ifFalse: [ ^ aDefinition ].
	source := aDefinition source.
	method := OCParser parseFaultyMethod: source.
	(method pragmas anySatisfy: [ :each | each selector = #baseline ]) ifFalse: [ ^ aDefinition ].
	line := '{1} for: #common do: [ {1} group: {2} with: {3} ].' format: {
		        method arguments first name.
		        group printString.
		        members printString }.
	^ self definition: aDefinition withSource: (method statements ifEmpty: [ source , String cr , line ] ifNotEmpty: [ :statements |
		   | start |
		   start := statements first start.
		   (source first: start - 1) , line , String cr , (source allButFirst: start - 1) ])
]
