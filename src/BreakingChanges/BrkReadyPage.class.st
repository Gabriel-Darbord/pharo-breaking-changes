"
I write what a check of the new version selection found. I have what the page of one project and the page of a catalog share.
"
Class {
	#name : 'BrkReadyPage',
	#superclass : 'BrkPage',
	#category : 'BreakingChanges-Ready',
	#package : 'BreakingChanges',
	#tag : 'Ready'
}

{ #category : 'writing - parts' }
BrkReadyPage >> linkTo: aRepositoryName [

	^ '[{1}](https://github.com/{1})' format: { aRepositoryName }
]

{ #category : 'writing - parts' }
BrkReadyPage >> plural: aNumber of: aString [

	^ aNumber = 1
		  ifTrue: [ '1 ' , aString ]
		  ifFalse: [ aNumber printString , ' ' , aString , 's' ]
]

{ #category : 'writing - parts' }
BrkReadyPage >> quoted: aString [
	"Code inside a line of Markdown."

	^ (aString includes: $`)
		  ifTrue: [ '`` ' , aString , ' ``' ]
		  ifFalse: [ '`' , aString , '`' ]
]

{ #category : 'writing - parts' }
BrkReadyPage >> writeLines: lines indent: anInteger [

	lines do: [ :each |
		self line: ('{1}- [{2} {3}, line {4}]({5}) {6}: {7}' format: {
			 (String new: anInteger withAll: Character space).
			 each repository.
			 each version.
			 each number.
			 each url.
			 each role.
			 (self quoted: each text) }) ]
]
