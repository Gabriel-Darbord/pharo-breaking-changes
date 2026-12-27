"
I send letters to an object that a user makes.
"
Class {
	#name : 'PltPost',
	#superclass : 'Object',
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'sending' }
PltPost >> send: aLetter to: aBin [

	aBin open.
	^ aBin accept: aLetter
]

{ #category : 'sending' }
PltPost >> sendAll: letters to: aBin [

	| answers |
	answers := letters collect: [ :each | aBin accept: each ].
	aBin close.
	^ answers
]
