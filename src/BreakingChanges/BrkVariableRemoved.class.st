"
A slot, a class variable or a pool of a class is gone. Only a subclass, or an extension method, can see it.

My variable kind is #slot, #classVariable or #pool.
"
Class {
	#name : 'BrkVariableRemoved',
	#superclass : 'BrkClassBreak',
	#instVars : [
		'variableName',
		'variableKind'
	],
	#category : 'BreakingChanges-Breaks',
	#package : 'BreakingChanges',
	#tag : 'Breaks'
}

{ #category : 'converting' }
BrkVariableRemoved >> asJSON [

	^ super asJSON
		  at: 'variable' put: variableName asString;
		  yourself
]

{ #category : 'private' }
BrkVariableRemoved >> codeOfSubclass [
	"A user sees the variable from a subclass."

	^ '| subclass |
subclass := {1} newAnonymousSubclass.
subclass compile: ''readTheVariable ^ {2}''.
subclass basicNew readTheVariable' format: {
			  self classExpression.
			  variableName }
]

{ #category : 'accessing' }
BrkVariableRemoved >> kind [

	^ {
		  (#slot -> 'slot-removed').
		  (#classVariable -> 'class-variable-removed').
		  (#pool -> 'pool-removed') } asDictionary at: variableKind
]

{ #category : 'private' }
BrkVariableRemoved >> noun [

	^ {
		  (#slot -> 'slot').
		  (#classVariable -> 'class variable').
		  (#pool -> 'pool') } asDictionary at: variableKind
]

{ #category : 'proofs' }
BrkVariableRemoved >> questions [

	variableKind = #pool ifFalse: [ ^ { (BrkSnippet question: self codeOfSubclass expecting: #( 'ndeclared' 'ompilation' )) } ].
	^ { (BrkSnippet question: ('self assert: ({1} sharedPools includes: {2})' format: {
				    self classExpression.
				    variableName })) }
]

{ #category : 'accessing' }
BrkVariableRemoved >> sentence [

	^ '`{1}` no longer has the {2} `{3}`' format: {
			  oldClass name.
			  self noun.
			  variableName }
]

{ #category : 'accessing' }
BrkVariableRemoved >> subject [

	^ '{1} {2}' format: {
			  oldClass name.
			  variableName }
]

{ #category : 'initialization' }
BrkVariableRemoved >> variable: aSymbol kind: aKind [

	variableName := aSymbol.
	variableKind := aKind
]

{ #category : 'accessing' }
BrkVariableRemoved >> variableName [

	^ variableName
]

{ #category : 'visibility' }
BrkVariableRemoved >> visibilityIn: someRules [

	^ someRules visibilityOfVariable: variableName in: oldClass
]
