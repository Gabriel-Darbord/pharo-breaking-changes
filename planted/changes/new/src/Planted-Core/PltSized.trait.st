"
I am still a trait, with one more method.
"
Trait {
	#name : 'PltSized',
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'accessing' }
PltSized >> isSmall [

	^ self size < 2
]

{ #category : 'accessing' }
PltSized >> size [

	^ 1
]
