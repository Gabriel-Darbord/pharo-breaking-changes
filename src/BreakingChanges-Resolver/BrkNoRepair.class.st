"
I say what a person must decide, when no rule can choose the repair.

	BrkNoRepair in: 'github://o/a' at: 'v1.0.0' advice: 'Ask for one repository, not for two.'
"
Class {
	#name : 'BrkNoRepair',
	#superclass : 'BrkRepair',
	#instVars : [
		'advice'
	],
	#category : 'BreakingChanges-Resolver',
	#package : 'BreakingChanges-Resolver'
}

{ #category : 'instance creation' }
BrkNoRepair class >> in: aRepository at: aVersion advice: aString [

	^ self new
		  setRepository: aRepository version: aVersion;
		  setAdvice: aString;
		  yourself
]

{ #category : 'testing' }
BrkNoRepair >> canBeTried [

	^ false
]

{ #category : 'initialization' }
BrkNoRepair >> setAdvice: aString [

	advice := aString
]

{ #category : 'accessing' }
BrkNoRepair >> text [

	^ advice
]
