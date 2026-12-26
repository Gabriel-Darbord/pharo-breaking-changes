"
A slot, a class variable or a pool of a class is gone. Only a subclass, or an extension method, can see it.

My variable kind is #slot, #classSlot, #classVariable or #pool. A #classSlot is a variable of the class side.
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
BrkVariableRemoved >> behaviorName [
	"The class side has variables of its own."

	^ variableKind = #classSlot
		  ifTrue: [ oldClass name , ' class' ]
		  ifFalse: [ oldClass name asString ]
]

{ #category : 'private' }
BrkVariableRemoved >> codeOfSubclass [
	"A user sees the variable from a subclass."

	^ (variableKind = #classSlot
		   ifTrue: [
				   '| subclass |
subclass := {1} newAnonymousSubclass.
subclass class compile: ''readTheVariable ^ {2}''.
subclass readTheVariable' ]
		   ifFalse: [
				   '| subclass |
subclass := {1} newAnonymousSubclass.
subclass compile: ''readTheVariable ^ {2}''.
subclass basicNew readTheVariable' ]) format: {
			  self classExpression.
			  variableName }
]

{ #category : 'accessing' }
BrkVariableRemoved >> kind [

	^ {
		  (#slot -> 'slot-removed').
		  (#classSlot -> 'class-slot-removed').
		  (#classVariable -> 'class-variable-removed').
		  (#pool -> 'pool-removed') } asDictionary at: variableKind
]

{ #category : 'private' }
BrkVariableRemoved >> noun [

	^ {
		  (#slot -> 'slot').
		  (#classSlot -> 'slot').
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
			  self behaviorName.
			  self noun.
			  variableName }
]

{ #category : 'accessing' }
BrkVariableRemoved >> subject [

	^ '{1} {2}' format: {
			  self behaviorName.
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

	^ variableKind = #classSlot
		  ifTrue: [ someRules visibilityOfClassSlot: variableName in: oldClass ]
		  ifFalse: [ someRules visibilityOfVariable: variableName in: oldClass ]
]
