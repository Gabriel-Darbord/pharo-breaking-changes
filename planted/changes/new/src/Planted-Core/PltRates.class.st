"
I am a pool.
"
Class {
	#name : 'PltRates',
	#superclass : 'SharedPool',
	#classVars : [
		'HighestRate'
	],
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'class initialization' }
PltRates class >> initialize [ HighestRate := 5
]
