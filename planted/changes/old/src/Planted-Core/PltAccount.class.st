"
My subclass uses my variables, so other subclasses can do it too. Nobody uses the slot `secret`.
"
Class {
	#name : 'PltAccount',
	#superclass : 'PltRecord',
	#instVars : [
		'owner',
		'balance',
		'secret'
	],
	#classVars : [
		'Bank',
		'Currency'
	],
	#pools : [
		'PltLimits',
		'PltRates'
	],
	#classInstVars : [
		'registry',
		'lastNumber'
	],
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'accessing' }
PltAccount >> balance [

	^ balance ifNil: [ 0 ]
]

{ #category : 'accessing' }
PltAccount >> isSecret [

	^ secret = true
]
