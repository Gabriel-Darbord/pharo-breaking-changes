"
I am a pool.
"
Class {
	#name : 'PltLimits',
	#superclass : 'SharedPool',
	#classVars : [
		'HighestBalance'
	],
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'class initialization' }
PltLimits class >> initialize [ HighestBalance := 100
]
