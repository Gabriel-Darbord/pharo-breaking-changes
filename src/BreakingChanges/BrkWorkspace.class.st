"
I am the folder where the two versions of a project are laid out and loaded. I also hold the choices that are the same for both: the clean image to begin with, the time limits, the baseline and its groups.

	BrkWorkspace
		folder: 'comparison' asFileReference
		stockImage: (BrkImage vm: '/pharo-vm/pharo' file: 'Pharo.image' asFileReference)
"
Class {
	#name : 'BrkWorkspace',
	#superclass : 'Object',
	#instVars : [
		'folder',
		'stockImage',
		'loadSeconds',
		'scriptSeconds',
		'testSeconds',
		'clones',
		'groups',
		'baselineName'
	],
	#category : 'BreakingChanges-Images',
	#package : 'BreakingChanges',
	#tag : 'Images'
}

{ #category : 'instance creation' }
BrkWorkspace class >> folder: aFileReference stockImage: anImage [

	^ self new setFolder: aFileReference stockImage: anImage
]

{ #category : 'loading' }
BrkWorkspace class >> writePackage: aName in: aFolder [
	"A package of this image as files, for an image that does not have the tool."

	| package version |
	aFolder exists ifTrue: [ ^ aFolder ].
	package := MCPackage named: aName.
	version := MCVersion new
		           setPackage: package
		           info: MCVersionInfo new
		           snapshot: package snapshot
		           dependencies: #(  ).
	TonelWriter fileOut: version on: aFolder ensureCreateDirectory.
	^ aFolder
]

{ #category : 'accessing' }
BrkWorkspace >> baselineName [
	"Without `BaselineOf`, or nil to let me choose."

	^ baselineName
]

{ #category : 'accessing' }
BrkWorkspace >> baselineName: aString [

	baselineName := aString
]

{ #category : 'loading' }
BrkWorkspace >> cleanClones [
	"A load that was stopped can leave a clone with half of its files, or with the lock of Git. Iceberg then refuses the clone in each later load. Without it, Iceberg makes a new one."

	clones exists ifFalse: [ ^ self ].
	(BrkCommand
		 line: 'find . -maxdepth 5 -type d -name .git | while read -r git; do
	clone=${git%/.git}
	if [ -e "$git/index.lock" ] || [ -n "$(git -C "$clone" status --porcelain 2>&1)" ]; then rm -rf "$clone"; fi
done'
		 in: clones)
		seconds: 120;
		run
]

{ #category : 'accessing' }
BrkWorkspace >> clones [
	"The Git repositories of the dependencies. The images share them, so that each one comes once."

	^ clones
]

{ #category : 'accessing' }
BrkWorkspace >> clones: aFileReference [

	clones := aFileReference
]

{ #category : 'loading' }
BrkWorkspace >> emptyClonesFor: aName [
	"A folder of its own, for the version of this name."

	| own |
	own := folder / ('clones-' , aName).
	own exists ifTrue: [
			(BrkCommand
				 arguments: {
						 'rm'.
						 '-rf'.
						 own fullName }
				 in: folder)
				seconds: 120;
				run ].
	^ own ensureCreateDirectory
]

{ #category : 'accessing' }
BrkWorkspace >> folder [

	^ folder
]

{ #category : 'accessing' }
BrkWorkspace >> groups [
	"The groups to load, or nil to let me choose."

	^ groups
]

{ #category : 'accessing' }
BrkWorkspace >> groups: aCollection [

	groups := aCollection
]

{ #category : 'initialization' }
BrkWorkspace >> initialize [

	super initialize.
	loadSeconds := 900.
	scriptSeconds := 20.
	testSeconds := 600
]

{ #category : 'loading' }
BrkWorkspace >> load: aVersion named: aName with: names [
	"The names are the groups and packages that the other version loaded, or nil."

	^ (BrkLoadedVersion workspace: self version: aVersion named: aName)
		  alsoLoad: names;
		  load;
		  yourself
]

{ #category : 'accessing' }
BrkWorkspace >> loadSeconds [

	^ loadSeconds
]

{ #category : 'accessing' }
BrkWorkspace >> loadSeconds: anInteger [

	loadSeconds := anInteger
]

{ #category : 'accessing' }
BrkWorkspace >> scriptSeconds [

	^ scriptSeconds
]

{ #category : 'accessing' }
BrkWorkspace >> scriptSeconds: anInteger [

	scriptSeconds := anInteger
]

{ #category : 'initialization' }
BrkWorkspace >> setFolder: aFileReference stockImage: anImage [

	folder := aFileReference ensureCreateDirectory.
	stockImage := anImage.
	clones := folder / 'clones'
]

{ #category : 'accessing' }
BrkWorkspace >> stockImage [

	^ stockImage
]

{ #category : 'accessing' }
BrkWorkspace >> testSeconds [

	^ testSeconds
]

{ #category : 'accessing' }
BrkWorkspace >> testSeconds: anInteger [

	testSeconds := anInteger
]

{ #category : 'loading' }
BrkWorkspace >> useSettings: someSettings [
	"What the caller already chose wins."

	baselineName ifNil: [ baselineName := someSettings baselineName ].
	groups ifNil: [ groups := someSettings groups ]
]

{ #category : 'loading' }
BrkWorkspace >> workerFolder [
	"My worker as files, taken from this image."

	^ self class writePackage: 'BreakingChanges-Worker' in: folder / 'worker'
]
