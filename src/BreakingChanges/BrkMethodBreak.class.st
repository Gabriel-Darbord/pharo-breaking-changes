"
I am a break about one method. My new method is nil when the method is gone.
"
Class {
	#name : 'BrkMethodBreak',
	#superclass : 'BrkClassBreak',
	#instVars : [
		'method',
		'newMethod'
	],
	#category : 'BreakingChanges-Breaks',
	#package : 'BreakingChanges',
	#tag : 'Breaks'
}

{ #category : 'converting' }
BrkMethodBreak >> asJSON [

	^ super asJSON
		  at: 'side' put: (self isClassSide
				   ifTrue: [ 'class' ]
				   ifFalse: [ 'instance' ]);
		  at: 'selector' put: self selector asString;
		  yourself
]

{ #category : 'proofs' }
BrkMethodBreak >> callsFrom: aSnippetFinder [

	^ aSnippetFinder snippetsSending: self selector to: oldClass
]

{ #category : 'testing' }
BrkMethodBreak >> isClassSide [

	^ method isClassSide
]

{ #category : 'explaining' }
BrkMethodBreak >> isIn: aStack [

	^ aStack includes: method name
]

{ #category : 'explaining' }
BrkMethodBreak >> isReceiverOf: aTestResult [
	"`Counter class` is the receiver of a class side method."

	^ (aTestResult receiver endsWith: ' class') = self isClassSide and: [
			  self isReceiver: (aTestResult receiver copyReplaceAll: ' class' with: '') ]
]

{ #category : 'accessing' }
BrkMethodBreak >> method [

	^ method
]

{ #category : 'initialization' }
BrkMethodBreak >> method: anOldMethod newMethod: aNewMethod [

	method := anOldMethod.
	newMethod := aNewMethod
]

{ #category : 'accessing' }
BrkMethodBreak >> newMethod [

	^ newMethod
]

{ #category : 'accessing' }
BrkMethodBreak >> packageName [

	^ method packageName
]

{ #category : 'proofs' }
BrkMethodBreak >> receiverExpression [

	^ self isClassSide
		  ifTrue: [ self classExpression ]
		  ifFalse: [ self classExpression , ' basicNew' ]
]

{ #category : 'accessing' }
BrkMethodBreak >> selector [

	^ method selector
]

{ #category : 'accessing' }
BrkMethodBreak >> subject [

	^ method name
]

{ #category : 'visibility' }
BrkMethodBreak >> visibilityIn: someRules [

	^ someRules visibilityOfMethod: method
]
