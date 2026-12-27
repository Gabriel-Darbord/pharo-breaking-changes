"
I am the answer for a program, as JSON. The page `docs/answer.md` describes my fields.

	STONJSON fromString: (BrkAnswerFile for: check) contents
"
Class {
	#name : 'BrkAnswerFile',
	#superclass : 'BrkDocument',
	#category : 'BreakingChanges-Answer',
	#package : 'BreakingChanges',
	#tag : 'Answer'
}

{ #category : 'accessing' }
BrkAnswerFile >> answer [

	^ OrderedDictionary new
		  at: 'old' put: check oldLabel;
		  at: 'new' put: check newLabel;
		  at: 'complete' put: check isComplete;
		  at: 'level' put: (check advice level ifNotNil: [ :level | level asString ]);
		  at: 'nextVersion' put: check advice nextVersion;
		  at: 'breaks' put: (check breaks collect: [ :each | each asJSON ] as: Array);
		  at: 'behaviour' put: (check behaviourChanges collect: [ :each | each asJSON ] as: Array);
		  at: 'added' put: check additions asArray;
		  at: 'deprecated' put: (check deprecations collect: [ :each | each name ] as: Array);
		  at: 'tests' put: self tests;
		  at: 'problems' put: check problems asArray;
		  yourself
]

{ #category : 'accessing' }
BrkAnswerFile >> fileName [

	^ 'report.json'
]

{ #category : 'private' }
BrkAnswerFile >> tests [

	^ check tests ifNotNil: [ :tests |
			  OrderedDictionary new
				  at: 'passedBefore' put: tests count;
				  at: 'failedAfter' put: (tests failures collect: [ :each | each asJSON ] as: Array);
				  at: 'unstable' put: tests unstable asArray;
				  yourself ]
]

{ #category : 'writing' }
BrkAnswerFile >> writeContents [

	stream nextPutAll: (STONJSON toStringPretty: self answer)
]
