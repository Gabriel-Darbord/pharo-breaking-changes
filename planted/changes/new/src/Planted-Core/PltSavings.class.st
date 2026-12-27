"
I use the variables of my superclass.
"
Class {
	#name : 'PltSavings',
	#superclass : 'PltAccount',
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'accessing' }
PltSavings class >> describe [

	^ { lastNumber }
]

{ #category : 'accessing' }
PltSavings >> bestRate [

	^ HighestRate
]

{ #category : 'accessing' }
PltSavings >> describe [

	^ {
		  Currency.
		  balance }
]

{ #category : 'accessing' }
PltSavings >> isFull [

	^ self balance >= 100
]
