"
I am a break for the baseline of a user: a group or a package that a user can ask for is gone, a project that came with this one no longer comes, or a version of Pharo no longer loads it.

My name kind is #group, #package, #dependency or #pharo.
"
Class {
	#name : 'BrkBaselineBreak',
	#superclass : 'BrkBreak',
	#instVars : [
		'name',
		'nameKind',
		'details'
	],
	#category : 'BreakingChanges-Breaks',
	#package : 'BreakingChanges',
	#tag : 'Breaks'
}

{ #category : 'accessing' }
BrkBaselineBreak >> details [

	^ details
]

{ #category : 'accessing' }
BrkBaselineBreak >> kind [

	^ {
		  (#baseline -> 'baseline-removed').
		  (#group -> 'baseline-group-removed').
		  (#package -> 'baseline-package-removed').
		  (#dependency -> 'dependency-changed').
		  (#pharo -> 'pharo-version-dropped') } asDictionary at: nameKind
]

{ #category : 'accessing' }
BrkBaselineBreak >> name [

	^ name
]

{ #category : 'initialization' }
BrkBaselineBreak >> name: aString kind: aKind details: aText [

	name := aString.
	nameKind := aKind.
	details := aText
]

{ #category : 'accessing' }
BrkBaselineBreak >> nameKind [

	^ nameKind
]

{ #category : 'proofs' }
BrkBaselineBreak >> questions [
	"The baseline is loaded in both images. To drop a version of Pharo is shown by the load itself."

	nameKind = #baseline ifTrue: [ ^ { (BrkSnippet question: ('BaselineOf{1} name' format: { name }) expecting: #( 'Undeclared' )) } ].
	(#( #group #package ) includes: nameKind) ifFalse: [ ^ #(  ) ].
	^ { (BrkSnippet question: ('| version |
version := BaselineOf{1} version.
self assert: (version groups , version packages anySatisfy: [ :each | each name asString = {2} ])' format: {
				    details.
				    name printString })) }
]

{ #category : 'accessing' }
BrkBaselineBreak >> sentence [

	^ ({
		   (#baseline -> 'The baseline `{1}` is gone').
		   (#group -> 'The baseline no longer has the group `{1}`').
		   (#package -> 'The baseline no longer has the package `{1}`').
		   (#pharo -> 'The project no longer loads in Pharo {1}: {2}') } asDictionary at: nameKind) format: {
			  name.
			  details }
]

{ #category : 'accessing' }
BrkBaselineBreak >> subject [

	^ name
]
