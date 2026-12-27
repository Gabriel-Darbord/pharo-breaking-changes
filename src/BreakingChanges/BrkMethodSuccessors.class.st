"
I find what a user can call in place of a method that is gone. I ask, in this order:

- the author: the old version may already say it, in `deprecated:transformWith:` or in the text of `deprecated:`;
- the code: a new method of the same class with the same body has only another name;
- the project: when its own methods stopped to call one message and began to call another one, a user probably has to do the same.

The last idea, and its limits (at most three calls less and three calls more in one method, no selector that everybody uses), come from DepMiner, the work of Oleksandr Zaitsev on the evolution of Pharo libraries.
"
Class {
	#name : 'BrkMethodSuccessors',
	#superclass : 'Object',
	#instVars : [
		'comparison',
		'changedCalls'
	],
	#category : 'BreakingChanges-Comparison',
	#package : 'BreakingChanges',
	#tag : 'Comparison'
}

{ #category : 'instance creation' }
BrkMethodSuccessors class >> comparison: aComparison [

	^ self new setComparison: aComparison
]

{ #category : 'private' }
BrkMethodSuccessors >> changedCalls [
	"For each message that the methods of the project no longer send, the messages that came in the same method."

	changedCalls ifNotNil: [ ^ changedCalls ].
	changedCalls := Dictionary new.
	comparison changedMethodsDo: [ :oldMethod :newMethod |
			| gone came |
			gone := oldMethod sends copyWithoutAll: newMethod sends.
			came := newMethod sends copyWithoutAll: oldMethod sends.
			((gone size between: 1 and: 3) and: [ came size between: 1 and: 3 ]) ifTrue: [
				gone do: [ :each | (changedCalls at: each ifAbsentPut: [ Bag new ]) addAll: came ] ] ].
	^ changedCalls
]

{ #category : 'private' }
BrkMethodSuccessors >> fromAuthorFor: aMethod in: aNewClass [

	| rule |
	aMethod isDeprecated ifFalse: [ ^ nil ].
	rule := aMethod transformation.
	rule ifNil: [ ^ BrkReplacement text: (self textOfDeprecation: aMethod deprecation) ].
	^ (BrkReplacement text: ('write `{1}`' format: { (rule value copyWithout: $`) }))
		  pattern: rule key newPattern: rule value;
		  yourself
]

{ #category : 'private' }
BrkMethodSuccessors >> fromBodyFor: aMethod in: aNewClass [

	| body twin |
	(aNewClass isNil or: [ aMethod isTrivial ]) ifTrue: [ ^ nil ].
	body := aMethod body.
	twin := (aNewClass methodsOnClassSide: aMethod isClassSide)
		        detect: [ :each | (comparison isNewMethod: each) and: [ each body = body ] ]
		        ifNone: [ ^ nil ].
	^ (BrkReplacement class: twin behaviorName selector: twin selector reason: 'it has the same code')
		  renameFrom: aMethod selector;
		  yourself
]

{ #category : 'private' }
BrkMethodSuccessors >> fromCallsFor: aMethod in: aNewClass [

	| calls selector |
	aNewClass ifNil: [ ^ nil ].
	calls := self changedCalls at: aMethod selector ifAbsent: [ ^ nil ].
	selector := calls sortedCounts
		            detect: [ :each | self isNew: each value in: aNewClass classSide: aMethod isClassSide ]
		            ifFound: [ :each | each value ]
		            ifNone: [ ^ nil ].
	^ BrkReplacement
		  class: (aMethod isClassSide
				   ifTrue: [ aNewClass name , ' class' ]
				   ifFalse: [ aNewClass name ])
		  selector: selector
		  reason: 'the project itself calls it now, where it called the old one'
]

{ #category : 'private' }
BrkMethodSuccessors >> fromOtherClassFor: aMethod [

	| twins |
	aMethod isTrivial ifTrue: [ ^ nil ].
	twins := (comparison newMethodsNamed: aMethod selector) select: [ :each | each body = aMethod body ].
	^ twins size = 1 ifTrue: [
		  BrkReplacement class: twins first behaviorName selector: aMethod selector reason: 'it has the same code' ]
]

{ #category : 'private' }
BrkMethodSuccessors >> isNew: aSelector in: aNewClass classSide: aBoolean [
	"A user could already call the other methods."

	^ (aNewClass lookup: aSelector classSide: aBoolean) ifNil: [ false ] ifNotNil: [ :method | comparison isNewMethod: method ]
]

{ #category : 'accessing' }
BrkMethodSuccessors >> replacementOf: aMethod in: aNewClass [
	"aNewClass is the class that users of the method have now. It is nil when there is none."

	^ (self fromAuthorFor: aMethod in: aNewClass) ifNil: [
			  (self fromBodyFor: aMethod in: aNewClass) ifNil: [
				  (self fromCallsFor: aMethod in: aNewClass) ifNil: [ self fromOtherClassFor: aMethod ] ] ]
]

{ #category : 'initialization' }
BrkMethodSuccessors >> setComparison: aComparison [

	comparison := aComparison
]

{ #category : 'private' }
BrkMethodSuccessors >> textOfDeprecation: aMessageNode [

	| argument |
	argument := aMessageNode arguments first.
	^ argument isLiteralNode
		  ifTrue: [ argument value asString ]
		  ifFalse: [ 'The author already said that nobody should use it' ]
]
