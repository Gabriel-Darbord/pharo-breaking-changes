"
I am one line of a stack: a method that ran. My receiver is the name of the class of the object that ran it. My writer is the name of the class that has the method, which can be a superclass.

	(BrkCall from: 'Counter(Bag)>>#add:') writer ""'Bag'""

"
Class {
	#name : 'BrkCall',
	#superclass : 'Object',
	#instVars : [
		'receiver',
		'writer',
		'selector'
	],
	#category : 'BreakingChanges-Images',
	#package : 'BreakingChanges',
	#tag : 'Images'
}

{ #category : 'instance creation' }
BrkCall class >> from: aString [
	"`Counter(Bag)>>#add:`, or `Counter class>>#new` when the class of the receiver has the method. Pharo itself writes no `#`."

	| end classes selector |
	end := aString findString: '>>'.
	classes := aString first: end - 1.
	selector := aString allButFirst: end + 1.
	^ self new
		  setReceiver: (classes copyUpTo: $()
		  writer: ((classes includes: $()
				   ifTrue: [ (classes copyAfter: $() copyUpTo: $) ]
				   ifFalse: [ classes ])
		  selector: ((selector beginsWith: '#')
				   ifTrue: [ selector allButFirst ]
				   ifFalse: [ selector ])
]

{ #category : 'testing' }
BrkCall >> isClassSide [
	"A class can also run a method of the instance side, such as one of Object."

	^ writer endsWith: ' class'
]

{ #category : 'printing' }
BrkCall >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: receiver;
		nextPutAll: ' runs ';
		nextPutAll: writer;
		nextPutAll: '>>#';
		nextPutAll: selector;
		nextPut: $)
]

{ #category : 'accessing' }
BrkCall >> receiver [
	"The name of a class, without ` class` when I ran on the class side."

	^ self isClassSide
		  ifTrue: [ receiver withoutSuffix: ' class' ]
		  ifFalse: [ receiver ]
]

{ #category : 'accessing' }
BrkCall >> selector [

	^ selector
]

{ #category : 'initialization' }
BrkCall >> setReceiver: aClassName writer: anotherClassName selector: aSelector [

	receiver := aClassName.
	writer := anotherClassName.
	selector := aSelector
]

{ #category : 'accessing' }
BrkCall >> writer [

	^ writer withoutSuffix: ' class'
]
