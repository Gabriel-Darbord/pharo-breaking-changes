"
I am a test of the old version.
"
Class {
	#name : 'PltShelfTest',
	#superclass : 'TestCase',
	#category : 'Planted-Core-Tests',
	#package : 'Planted-Core-Tests'
}

{ #category : 'tests' }
PltShelfTest >> testBooksCollect [

	self assert: (PltShelf new booksCollect: [ :each | each * 2 ]) equals: #( 6 2 4 )
]

{ #category : 'tests' }
PltShelfTest >> testBooksDo [

	| sum |
	sum := 0.
	PltShelf standard booksDo: [ :each :index | sum := sum + (each * index) ].
	self assert: sum equals: 11
]
