"
I test how a list of projects is read, in which order they are checked, and which repairs come first.
"
Class {
	#name : 'BrkCatalogTest',
	#superclass : 'BrkGitTestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'private' }
BrkCatalogTest >> catalogOf: projects [

	^ BrkCatalog new
		  setProjects: projects leftOut: #(  );
		  yourself
]

{ #category : 'private' }
BrkCatalogTest >> clone: aName asking: addresses [
	"A repository in my folder, whose baseline asks for these ones."

	| root |
	root := folder.
	folder := (root / aName) ensureCreateDirectory.
	[
		self git: #( 'init' '--quiet' '--initial-branch=main' ).
		(folder / 'BaselineOfX') ensureCreateDirectory.
		self
			commit: (String lf join: (addresses collect: [ :each | 'spec repository: ''github://' , each , '''' ]))
			to: 'BaselineOfX/BaselineOfX.class.st'
			tag: 'v1.0.0' ] ensure: [ folder := root ]
]

{ #category : 'private' }
BrkCatalogTest >> namesIn: aCatalog [

	^ aCatalog projects collect: [ :each | each name ] as: Array
]

{ #category : 'tests' }
BrkCatalogTest >> testReadsJSON [
	"One address that cannot be used stops none of the others."

	| catalog |
	catalog := BrkCatalog readFrom: '{ "projects": [
	{ "repository_url": "https://github.com/o/a" },
	{ "repository_url": "https://github.com/o/b.git" },
	{ "repository_url": "https://gitlab.com/o/c" },
	{ "repository_url": "https://github.com/../.." },
	{ "name": "d" } ] }'.
	self assert: (self namesIn: catalog) equals: #( 'o/a' 'o/b' ).
	self
		assert: catalog leftOut asArray
		equals: #( 'https://gitlab.com/o/c' 'https://github.com/../..' 'a project without an address' )
]

{ #category : 'tests' }
BrkCatalogTest >> testReadsLines [

	| catalog |
	catalog := BrkCatalog readFrom: '# those of the team

o/a v1.0.0
o/b  # the newest one
O/A v1.0.0
o/a v2.0.0
O/B
'.
	self assert: (catalog projects collect: [ :each | each label ]) equals: #( 'o/a v1.0.0' 'o/b' 'o/a v2.0.0' ).
	self should: [ BrkCatalog readFrom: 'o/a v1.0.0 v2.0.0' ] raise: BrkError.
	self should: [ BrkCatalog readFrom: 'Moose' ] raise: BrkError
]

{ #category : 'tests' }
BrkCatalogTest >> testRepairWithoutARepositoryIsForTheProject [

	| paper catalog |
	paper := BrkPaperAnswer new.
	catalog := self catalogOf: { (paper projectNamed: 'o/a' with: { (paper
		             faultIn: ''
		             at: nil
		             repair: 'Think.'
		             tried: false) }) }.
	self assert: (catalog releases collect: [ :each | each label ]) equals: #( 'o/a v1.0.0' )
]

{ #category : 'tests' }
BrkCatalogTest >> testSeveralVersionsOfOneProject [
	"Each one is checked, and the names say which one they are about."

	| paper catalog old new |
	paper := BrkPaperAnswer new.
	new := (paper projectNamed: 'o/a' with: { (paper faultIn: 'o/x' at: 'v1.0.0') })
		       version: 'v2.0.0';
		       yourself.
	old := paper projectNamed: 'o/a' with: { (paper faultIn: 'o/x' at: 'v1.0.0') }.
	catalog := self catalogOf: {
		           new.
		           old.
		           (paper projectNamed: 'o/b' with: #(  )) }.
	catalog sortByNeed.
	self assert: (catalog projects collect: [ :each | catalog nameOf: each ]) equals: #( 'o/a v1.0.0' 'o/a v2.0.0' 'o/b' ).
	self assert: catalog releases first projects equals: {
		old.
		new }.
	self deny: old fileName equals: new fileName
]

{ #category : 'tests' }
BrkCatalogTest >> testTheOrderOfTheAnswersChangesNothing [

	| paper projects pages |
	paper := BrkPaperAnswer new.
	projects := #( 'o/a' 'o/b' 'o/c' ) collect: [ :each |
		            paper projectNamed: each with: {
			            (paper faultIn: 'o/x' at: 'v1.0.0').
			            (paper faultIn: each at: 'v1.0.0') } ].
	pages := {
		         projects.
		         projects reversed } collect: [ :each |
			         | catalog |
			         catalog := self catalogOf: each.
			         catalog releases collect: [ :release | release label -> (release projects collect: [ :project | project name ]) ] ].
	self assert: pages first equals: pages second
]

{ #category : 'tests' }
BrkCatalogTest >> testTheRepairThatHelpsTheMostProjectsComesFirst [
	"Both wait for one repository that two projects need. Of the two others, one is enough for its project."

	| paper catalog releases |
	paper := BrkPaperAnswer new.
	catalog := self catalogOf: {
		           (paper projectNamed: 'o/a' with: {
			            (paper faultIn: 'o/x' at: 'v1.0.0').
			            (paper faultIn: 'o/b' at: 'v1.0.0') }).
		           (paper projectNamed: 'o/b' with: { (paper faultIn: 'o/x' at: 'v1.0.0') }).
		           (paper projectNamed: 'o/c' with: { (paper faultIn: 'o/c' at: 'v1.0.0') }).
		           (paper projectNamed: 'o/d' with: #(  )) }.
	releases := catalog releases.
	self assert: (releases collect: [ :each | each label ]) equals: #( 'o/x v1.0.0' 'o/c v1.0.0' 'o/b v1.0.0' ).
	self assert: (releases first projects collect: [ :each | each name ]) equals: #( 'o/a' 'o/b' ).
	self assert: (releases first projectsWithNoOther collect: [ :each | each name ]) equals: #( 'o/b' ).
	self assert: releases first changes size equals: 1.
	self assert: releases first changes first lines size equals: 1
]

{ #category : 'tests' }
BrkCatalogTest >> testThoseThatOthersNeedComeFirst [
	"a needs b, which needs c, and c and d need each other. The name of c has other capital letters in a baseline."

	| catalog |
	self clone: 'o/a' asking: #( 'o/b:v1/src' ).
	self clone: 'o/b' asking: #( 'O/C:v1.0.0' 'o/unknown' ).
	self clone: 'o/c' asking: #( 'o/d' ).
	self clone: 'o/d' asking: #( 'o/c' ).
	catalog := BrkCatalog readFrom: 'o/a
o/b
o/c
o/d
o/e'.
	catalog projects do: [ :each | each name = 'o/e' ifFalse: [ each readIn: folder ] ].
	catalog sortByNeed.
	self assert: (self namesIn: catalog) equals: #( 'o/c' 'o/d' 'o/b' 'o/a' 'o/e' ).
	self assert: (catalog projects collect: [ :each | catalog needersOf: each ]) equals: #( 3 3 1 0 0 )
]
