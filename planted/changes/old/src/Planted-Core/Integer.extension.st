Extension { #name : 'Integer' }

{ #category : '*Planted-Core' }
Integer >> asPltCounter [

	^ PltCounter new
		  jumpTo: self;
		  yourself
]

{ #category : '*Planted-Core' }
Integer >> pltDouble [

	^ self * 2
]
