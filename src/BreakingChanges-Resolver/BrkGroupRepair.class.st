"
I give back a group of a baseline that a version removed. The resolver takes the newest version, so I must be a version after all the others. `lastWith` is the last version that has the group: I do as if its baseline was published again.

	BrkGroupRepair in: 'github://o/a' at: 'v1.6.2' group: 'Tools' lastWith: 'v1.6.1' newVersion: 'v1.6.3'
"
Class {
	#name : 'BrkGroupRepair',
	#superclass : 'BrkRepair',
	#instVars : [
		'group',
		'lastWith',
		'newVersion'
	],
	#category : 'BreakingChanges-Resolver',
	#package : 'BreakingChanges-Resolver'
}

{ #category : 'instance creation' }
BrkGroupRepair class >> in: aRepository at: aVersion group: aName lastWith: anOldVersion newVersion: aNewVersion [

	^ self new
		  setRepository: aRepository version: aVersion;
		  setGroup: aName lastWith: anOldVersion newVersion: aNewVersion;
		  yourself
]

{ #category : 'initialization' }
BrkGroupRepair >> setGroup: aName lastWith: anOldVersion newVersion: aNewVersion [

	group := aName.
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

{ #category : 'trying' }
BrkGroupRepair >> versionToRead: aVersion of: aRepository [

	^ (aRepository = repository and: [ aVersion printString = newVersion ])
		  ifTrue: [ self branch: lastWith ]
		  ifFalse: [ aVersion ]
]

{ #category : 'trying' }
BrkGroupRepair >> versionsWithMine: versions of: aRepository [

	^ aRepository = repository
		  ifTrue: [ self planned: newVersion in: versions ]
		  ifFalse: [ versions ]
]
