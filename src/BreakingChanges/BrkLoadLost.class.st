"
The old version loads in this version of Pharo, and the new one does not. Both tried the default group alone, which every user can load.

The loads themselves are my proof. They need the network, so an error of the network makes me only possible.
"
Class {
	#name : 'BrkLoadLost',
	#superclass : 'BrkBaselineBreak',
	#category : 'BreakingChanges-Breaks',
	#package : 'BreakingChanges',
	#tag : 'Breaks'
}

{ #category : 'instance creation' }
BrkLoadLost class >> old: aLoadedVersion new: anotherLoadedVersion [

	^ self new setOld: aLoadedVersion new: anotherLoadedVersion
]

{ #category : 'private' }
BrkLoadLost >> isAboutTheNetwork: aMessage [

	^ #( 'resolve' 'connect' 'network' 'timed out' 'did not end in time' 'LGit' 'IceGenericError' 'Http' 'download' ) anySatisfy: [
		  :each | aMessage includesSubstring: each caseSensitive: false ]
]

{ #category : 'accessing' }
BrkLoadLost >> sentence [

	^ 'The project no longer loads in this version of Pharo: ' , details
]

{ #category : 'initialization' }
BrkLoadLost >> setOld: aLoadedVersion new: anotherLoadedVersion [

	self name: 'baseline' kind: #pharo details: anotherLoadedVersion problem.
	anotherLoadedVersion loadRun ifNil: [ ^ self ].
	proof := BrkSnippet
		         code: (anotherLoadedVersion loadExpressionFor: anotherLoadedVersion loadedNames from: '<folder of the version>')
		         origin: 'the load of the project'.
	proof
		oldRun: aLoadedVersion loadRun;
		newRun: anotherLoadedVersion loadRun.
	self verdict: ((self isAboutTheNetwork: details)
			 ifTrue: [ #possible ]
			 ifFalse: [ #certain ])
]

{ #category : 'accessing' }
BrkLoadLost >> subject [

	^ 'load'
]
