"
I test how a version is taken out of a Git repository. Each test makes a small repository in a temporary folder.
"
Class {
	#name : 'BrkGitProjectTest',
	#superclass : 'BrkGitTestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'running' }
BrkGitProjectTest >> setUp [
	"Two tagged versions. The second one marks its tests as not part of an archive."

	super setUp.
	self commit: 'one' to: 'code.txt' tag: 'v1.0.0'.
	self write: 'tests.txt export-ignore' to: '.gitattributes'.
	self write: 'test' to: 'tests.txt'.
	self commit: 'two' to: 'code.txt' tag: 'v2.0.0'
]

{ #category : 'tests' }
BrkGitProjectTest >> testExportsAVersion [

	| target |
	target := folder / 'exported'.
	(BrkGitProject in: folder) export: 'v1.0.0' to: target.
	self assert: (target / 'code.txt') contents equals: 'one'.
	self deny: (target / 'tests.txt') exists
]

{ #category : 'tests' }
BrkGitProjectTest >> testExportsWhatAnArchiveLeavesOut [

	| target |
	target := folder / 'exported'.
	(BrkGitProject in: folder) export: 'v2.0.0' to: target.
	self assert: (target / 'tests.txt') contents equals: 'test'
]

{ #category : 'tests' }
BrkGitProjectTest >> testFolderWithoutGit [

	| other |
	other := (FileLocator temp asFileReference / ('breaking-changes-test-' , UUID new asString36)) ensureCreateDirectory.
	[ self deny: (BrkGitProject in: other) isRepository ] ensure: [ other ensureDeleteAll ].
	self assert: (BrkGitProject in: folder) isRepository
]

{ #category : 'tests' }
BrkGitProjectTest >> testLastTag [
	"The commit has the tag v3.0.0. Changed packages come after it. Other files say nothing."

	| project |
	(folder / 'src' / 'Counter') ensureCreateDirectory.
	self commit: 'Package { #name : ''Counter'' }' to: 'src/Counter/package.st' tag: 'v3.0.0'.
	project := BrkGitProject in: folder.
	self assert: project lastTag equals: 'v2.0.0'.
	self write: 'new' to: 'notes.txt'.
	self assert: project lastTag equals: 'v2.0.0'.
	self write: 'Class { #name : ''Counter'' }' to: 'src/Counter/Counter.class.st'.
	self assert: project lastTag equals: 'v3.0.0'
]

{ #category : 'tests' }
BrkGitProjectTest >> testTagBefore [

	| project |
	project := BrkGitProject in: folder.
	self assert: (project tagBefore: 'HEAD') equals: 'v1.0.0'.
	self assert: (project tagBefore: 'v1.0.0') isNil
]

{ #category : 'tests' }
BrkGitProjectTest >> testUnknownVersionIsTold [

	| project |
	project := BrkGitProject in: folder.
	self assert: (project commitNamed: 'v3.0.0') isNil.
	self should: [ project export: 'v3.0.0' to: folder / 'exported' ] raise: BrkError
]
