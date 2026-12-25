"
I read the results that `BrkPair` writes, one file for each pair of versions, and make the tables of `evaluation/results.md`.

A pair counts when both versions load, and the new code loads with the old tests. I tell the other pairs apart, with the reason.

- The old tests: how many fail on the new code because a class, a method or a number of arguments is gone, and how many of these the tool reports.
- The proofs: how many of the certain breaks hold in two images that are loaded again.
- The authors: whether the tool asks for the same number as the author, a higher one or a lower one.
- The noise: the breaks in the patch versions whose old tests all pass.

	(BrkEvaluation in: 'work/results' asFileReference) report
"
Class {
	#name : 'BrkEvaluation',
	#superclass : 'Object',
	#instVars : [
		'results'
	],
	#category : 'BreakingChanges-Evaluation',
	#package : 'BreakingChanges-Evaluation'
}

{ #category : 'instance creation' }
BrkEvaluation class >> in: aFileReference [

	| files |
	files := (aFileReference filesMatching: '*.json') asArray sorted: [ :a :b | a basename < b basename ].
	^ self on: (files collect: [ :each | each readStreamDo: [ :stream | STONJSON fromStream: stream ] ])
]

{ #category : 'instance creation' }
BrkEvaluation class >> on: aCollection [

	^ self new setResults: aCollection
]

{ #category : 'running' }
BrkEvaluation class >> writeFrom: aFolderName to: aFileName [
	"The script `scripts/evaluate.sh` calls me at the end."

	| file |
	file := aFileName asFileReference.
	file ensureDelete.
	file writeStreamDo: [ :stream | stream nextPutAll: (self in: aFolderName asFileReference) report ]
]

{ #category : 'accessing' }
BrkEvaluation >> behavioursOf: aResult [

	^ ((aResult at: 'judge') at: 'failures') select: [ :each | (each at: 'found') isNil ]
]

{ #category : 'accessing' }
BrkEvaluation >> breaksOf: aResult public: aBoolean verdicts: verdicts [

	^ ((aResult at: 'answer') at: 'breaks') select: [ :each |
		  (each at: 'public') = aBoolean and: [ verdicts includes: (each at: 'verdict') ] ]
]

{ #category : 'accessing' }
BrkEvaluation >> certainOf: aResult [

	^ self breaksOf: aResult public: true verdicts: #( 'certain' )
]

{ #category : 'accessing' }
BrkEvaluation >> counted [

	^ results select: [ :each | (self problemOf: each) isNil ]
]

{ #category : 'accessing' }
BrkEvaluation >> failuresOf: aResult [
	"The old tests that a missing piece breaks."

	^ ((aResult at: 'judge') at: 'failures') reject: [ :each | (each at: 'found') isNil ]
]

{ #category : 'accessing' }
BrkEvaluation >> falseProofsOf: aResult [
	"A true break passes on the old version and fails on the new one."

	^ (aResult at: 'replays') reject: [ :each | (each at: 'old') and: [ (each at: 'new') not ] ]
]

{ #category : 'accessing' }
BrkEvaluation >> missesOf: aResult [

	^ (self failuresOf: aResult) reject: [ :each | each at: 'found' ]
]

{ #category : 'private' }
BrkEvaluation >> nameOf: aResult [

	^ '{1} {2} to {3}' format: {
			  (aResult at: 'project').
			  (aResult at: 'old').
			  (aResult at: 'new') }
]

{ #category : 'accessing' }
BrkEvaluation >> opinionOn: aResult [
	"How the advice compares with the number of the author."

	| levels author advice |
	levels := #( 'patch' 'minor' 'major' ).
	author := levels indexOf: (aResult at: 'authorLevel').
	advice := levels indexOf: ((aResult at: 'answer') at: 'level').
	author = advice ifTrue: [ ^ 'agreed' ].
	^ advice > author
		  ifTrue: [ 'stricter' ]
		  ifFalse: [ 'looser' ]
]

{ #category : 'accessing' }
BrkEvaluation >> possibleOf: aResult [

	^ self breaksOf: aResult public: true verdicts: #( 'possible' 'unchecked' )
]

{ #category : 'accessing' }
BrkEvaluation >> problemOf: aResult [
	"Nil when the pair counts."

	((aResult at: 'answer') at: 'complete') ifFalse: [ ^ ((aResult at: 'answer') at: 'problems') first ].
	((aResult at: 'judge') at: 'problems') ifNotEmpty: [ :problems | ^ problems first ].
	^ ((aResult at: 'judge') at: 'passedBefore') = 0
		  ifTrue: [ 'No old test passes with the old code' ]
		  ifFalse: [ nil ]
]

{ #category : 'accessing' }
BrkEvaluation >> quietPatches [
	"The pairs where nothing should be reported: the author says that nothing changed, and the old tests agree."

	^ self counted select: [ :each | (each at: 'authorLevel') = 'patch' and: [ ((each at: 'judge') at: 'failures') isEmpty ] ]
]

{ #category : 'report' }
BrkEvaluation >> report [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: '# Results';
				  lf;
				  lf;
				  nextPutAll: 'The script `scripts/evaluate.sh` writes this page from the pairs of versions in `pairs.json`.';
				  lf;
				  nextPutAll: 'The page [docs/evaluation.md](../docs/evaluation.md) says how it works and what the numbers mean.';
				  lf.
			  self
				  writeTotalsOn: stream;
				  writeAuthorsOn: stream;
				  writePairsOn: stream;
				  writeMissesOn: stream;
				  writeNoiseOn: stream;
				  writeProblemsOn: stream ]
]

{ #category : 'initialization' }
BrkEvaluation >> setResults: aCollection [

	results := aCollection
]

{ #category : 'private' }
BrkEvaluation >> sum: aBlock [

	^ self counted inject: 0 into: [ :sum :each | sum + (aBlock value: each) ]
]

{ #category : 'accessing' }
BrkEvaluation >> totals [
	"Associations of a label and a number. A proof is run again for each pair, also when its tests cannot run."

	| perVersion |
	perVersion := self versionsOfPharo collect: [ :version |
		              'Pairs on Pharo ' , version -> (self counted count: [ :each | (each at: 'pharo') = version ]) ].
	^ {
		  ('Pairs that count' -> self counted size).
		  ('Projects among them' -> (self counted collect: [ :each | each at: 'project' ] as: Set) size) } , perVersion , {
		  ('Old tests that pass on the old code' -> (self sum: [ :each | (each at: 'judge') at: 'passedBefore' ])).
		  ('Old tests that a missing piece breaks' -> (self sum: [ :each | (self failuresOf: each) size ])).
		  ('Of these, in the report' -> (self sum: [ :each | (self failuresOf: each) size - (self missesOf: each) size ])).
		  ('Of these, missed' -> (self sum: [ :each | (self missesOf: each) size ])).
		  ('Old tests that fail for another reason' -> (self sum: [ :each | (self behavioursOf: each) size ])).
		  ('Certain breaks run again in new images' -> (results sumNumbers: [ :each | (each at: 'replays') size ])).
		  ('Of these, not true' -> (results sumNumbers: [ :each | (self falseProofsOf: each) size ])) }
]

{ #category : 'accessing' }
BrkEvaluation >> versionsOfPharo [

	^ (self counted collect: [ :each | each at: 'pharo' ] as: Set) asArray sorted
]

{ #category : 'report' }
BrkEvaluation >> writeAuthorsOn: aStream [

	| levels |
	levels := #( 'patch' 'minor' 'major' ).
	self writeTitle: 'The number of the author and the advice' on: aStream.
	self writeHead: #( 'The author chose' 'Agreed' 'Tool stricter' 'Tool looser' ) on: aStream.
	levels do: [ :level |
			| opinions |
			opinions := (self counted select: [ :each | (each at: 'authorLevel') = level ])
				            collect: [ :each | self opinionOn: each ]
				            as: Bag.
			self writeRow: { level } , (#( 'agreed' 'stricter' 'looser' ) collect: [ :each | opinions occurrencesOf: each ]) on: aStream ]
]

{ #category : 'private' }
BrkEvaluation >> writeHead: cells on: aStream [

	self writeRow: cells on: aStream.
	self writeRow: (cells collect: [ :each | '---' ]) on: aStream
]

{ #category : 'report' }
BrkEvaluation >> writeMissesOn: aStream [

	| size |
	self writeTitle: 'Missed breaks and proofs that do not hold' on: aStream.
	size := aStream position.
	self counted do: [ :result |
			(self missesOf: result) do: [ :each |
					(aStream << '- ' << (self nameOf: result) << ', `' << (each at: 'test') << '`: ' << ((each at: 'cause') at: 'kind') << ', ')
						<< ((each at: 'message') truncateWithElipsisTo: 200);
						lf ] ].
	results do: [ :result |
			(self falseProofsOf: result) do: [ :each |
					(aStream << '- ' << (self nameOf: result) << ', `' << (each at: 'subject') << '`: ')
						<< ((each at: 'message') truncateWithElipsisTo: 200);
						lf ] ].
	aStream position = size ifTrue: [
			aStream
				<< 'None.';
				lf ]
]

{ #category : 'report' }
BrkEvaluation >> writeNoiseOn: aStream [

	self writeTitle: 'Breaks in quiet patch versions' on: aStream.
	aStream
		<<
			('The author chose a patch number and all the old tests pass, in {1} pairs. The tool still reports these public breaks there:'
				 format: { self quietPatches size });
		lf;
		lf.
	self quietPatches do: [ :result |
			(self certainOf: result) , (self possibleOf: result) do: [ :each |
					(aStream << '- ' << (self nameOf: result) << ', ' << (each at: 'verdict') << ': ')
						<< (each at: 'text');
						lf ] ]
]

{ #category : 'report' }
BrkEvaluation >> writePairsOn: aStream [

	self writeTitle: 'Each pair' on: aStream.
	self
		writeHead: #( 'Versions' 'Pharo' 'Author' 'Advice' 'Certain' 'Possible' 'Internal' 'Old tests' 'Broken by a missing piece'
			   'Missed' 'Fail for another reason' )
		on: aStream.
	self counted do: [ :each |
			self
				writeRow: {
						(self nameOf: each).
						(each at: 'pharo').
						(each at: 'authorLevel').
						((each at: 'answer') at: 'level').
						(self certainOf: each) size.
						(self possibleOf: each) size.
						(self breaksOf: each public: false verdicts: #( 'certain' 'possible' 'unchecked' )) size.
						((each at: 'judge') at: 'passedBefore').
						(self failuresOf: each) size.
						(self missesOf: each) size.
						(self behavioursOf: each) size }
				on: aStream ]
]

{ #category : 'report' }
BrkEvaluation >> writeProblemsOn: aStream [

	self writeTitle: 'Pairs that do not count' on: aStream.
	(results reject: [ :each | (self problemOf: each) isNil ])
		ifEmpty: [
				aStream
					<< 'None.';
					lf ]
		ifNotEmpty: [ :others |
				others do: [ :each |
						(aStream << '- ' << (self nameOf: each) << ' on Pharo ' << (each at: 'pharo') << ': ')
							<< ((self problemOf: each) lines first truncateWithElipsisTo: 250);
							lf ] ]
]

{ #category : 'private' }
BrkEvaluation >> writeRow: cells on: aStream [

	aStream nextPutAll: '|'.
	cells do: [ :each |
			aStream
				space;
				nextPutAll: each asString;
				nextPutAll: ' |' ].
	aStream lf
]

{ #category : 'private' }
BrkEvaluation >> writeTitle: aString on: aStream [

	aStream
		lf;
		nextPutAll: '## ';
		nextPutAll: aString;
		lf;
		lf
]

{ #category : 'report' }
BrkEvaluation >> writeTotalsOn: aStream [

	self writeTitle: 'In short' on: aStream.
	self writeHead: #( 'What' 'Number' ) on: aStream.
	self totals do: [ :each |
			self
				writeRow: {
						each key.
						each value }
				on: aStream ]
]
