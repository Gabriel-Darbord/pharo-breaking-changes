"
I count. Many of my methods change.

	PltCounter new increase; value
"
Class {
	#name : 'PltCounter',
	#superclass : 'PltNumberHolder',
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'counting' }
PltCounter >> beZero [

	value := 0
]

{ #category : 'deprecated' }
PltCounter >> clear [

	self deprecated: 'Use #beZero' transformWith: '`@receiver clear' -> '`@receiver beZero'.
	self beZero
]

{ #category : 'counting' }
PltCounter >> double [

	value := self value * 2 + 1.
	^ value
]

{ #category : 'counting' }
PltCounter >> increaseByOne [

	value := self value + 1.
	^ value
]

{ #category : 'counting' }
PltCounter >> jumpTo: aNumber [

	value := aNumber.
	^ value
]

{ #category : 'counting' }
PltCounter >> triple [

	| before |
	before := self value.
	value := before + before + before.
	^ value
]
