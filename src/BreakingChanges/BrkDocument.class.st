"
I am a file that the tool writes about a check that ran. Each subclass writes one, for one kind of reader.

	(BrkReport for: check) contents.
	(BrkReport for: check) writeIn: 'breaking-changes-report' asFileReference
"
Class {
	#name : 'BrkDocument',
	#superclass : 'BrkPage',
	#instVars : [
		'check'
	],
	#category : 'BreakingChanges-Answer',
	#package : 'BreakingChanges',
	#tag : 'Answer'
}

{ #category : 'instance creation' }
BrkDocument class >> for: aCheck [

	^ self new setCheck: aCheck
]

{ #category : 'instance creation' }
BrkDocument class >> writeAllFor: aCheck in: aFileReference [

	^ self subclasses collect: [ :each | (each for: aCheck) writeIn: aFileReference ]
]

{ #category : 'initialization' }
BrkDocument >> setCheck: aCheck [

	check := aCheck
]
