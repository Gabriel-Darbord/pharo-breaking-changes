"
I give a title and a subtitle to an object.
"
Trait {
	#name : 'PltTitled',
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}

{ #category : 'naming' }
PltTitled >> subtitle [

	^ 'Subtitle of ' , self class name
]

{ #category : 'naming' }
PltTitled >> title [

	^ 'Title of ' , self class name
]
