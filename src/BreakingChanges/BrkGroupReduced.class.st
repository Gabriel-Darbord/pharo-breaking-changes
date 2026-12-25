"
A group of the baseline no longer loads one of its packages. The package is still there, but a user who loads the group does not get it any more.
"
Class {
	#name : 'BrkGroupReduced',
	#superclass : 'BrkBaselineBreak',
	#instVars : [
		'groupName'
	],
	#category : 'BreakingChanges-Breaks',
	#package : 'BreakingChanges',
	#tag : 'Breaks'
}

{ #category : 'initialization' }
BrkGroupReduced >> group: aGroupName package: aPackageName baseline: aBaselineName [

	groupName := aGroupName.
	self name: aPackageName kind: #groupContent details: aBaselineName
]

{ #category : 'accessing' }
BrkGroupReduced >> kind [

	^ 'baseline-group-reduced'
]

{ #category : 'proofs' }
BrkGroupReduced >> questions [
	"A package can also come because another one requires it."

	^ { (BrkSnippet question: ('| version names index |
version := BaselineOf{1} version.
names := OrderedCollection with: {2}.
index := 1.
[ index <= names size ] whileTrue: [
	(version packagesForSpecNamed: (names at: index)) do: [ :package |
		names addAll: ((package requires copyWith: package name) reject: [ :each | names includes: each ]) ].
	index := index + 1 ].
self assert: (names includes: {3})' format: {
				    details.
				    groupName printString.
				    name printString })) }
]

{ #category : 'accessing' }
BrkGroupReduced >> sentence [

	^ 'The group `{1}` no longer loads the package `{2}`' format: {
			  groupName.
			  name }
]

{ #category : 'accessing' }
BrkGroupReduced >> subject [

	^ '{1} {2}' format: {
			  groupName.
			  name }
]
