"
I test the tables that come from the results of many pairs. The results are small dictionaries, as the JSON files hold them.
"
Class {
	#name : 'BrkEvaluationTest',
	#superclass : 'TestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'accessing' }
BrkEvaluationTest >> failure: aTestName found: aBoolean [
	"Nil for a failure that no missing piece explains."

	^ {
		  ('test' -> aTestName).
		  ('found' -> aBoolean).
		  ('message' -> 'It fails').
		  ('cause' -> { ('kind' -> 'message not understood') } asDictionary) } asDictionary
]

{ #category : 'accessing' }
BrkEvaluationTest >> resultFrom: aLevel advice: anotherLevel failures: failures replays: replays [

	^ {
		  ('project' -> 'Counter').
		  ('old' -> 'v1').
		  ('new' -> 'v2').
		  ('pharo' -> '13').
		  ('authorLevel' -> aLevel).
		  ('replays' -> replays).
		  ('judge' -> {
			   ('problems' -> #(  )).
			   ('passedBefore' -> 5).
			   ('failures' -> failures) } asDictionary).
		  ('answer' -> {
			   ('complete' -> true).
			   ('problems' -> #(  )).
			   ('level' -> anotherLevel).
			   ('breaks' -> #(  )) } asDictionary) } asDictionary
]

{ #category : 'tests' }
BrkEvaluationTest >> testFalseProof [

	| result proof |
	proof := {
		         ('subject' -> 'Counter').
		         ('old' -> true).
		         ('new' -> true).
		         ('message' -> '') } asDictionary.
	result := self
		          resultFrom: 'major'
		          advice: 'major'
		          failures: #(  )
		          replays: { proof }.
	self assertCollection: (BrkEvaluation on: { result }) totals includesAll: {
			('Certain breaks run again in new images' -> 1).
			('Of these, not true' -> 1) }
]

{ #category : 'tests' }
BrkEvaluationTest >> testMissedBreak [

	| result evaluation |
	result := self
		          resultFrom: 'patch'
		          advice: 'major'
		          failures: {
				          (self failure: 'CounterTest>>#testAdd' found: true).
				          (self failure: 'CounterTest>>#testReset' found: false).
				          (self failure: 'CounterTest>>#testPrint' found: nil) }
		          replays: #(  ).
	evaluation := BrkEvaluation on: { result }.
	self assertCollection: evaluation totals includesAll: {
			('Old tests that fail because of a break' -> 2).
			('Of these, in the report' -> 1).
			('Of these, missed' -> 1).
			('Old tests that fail for another reason' -> 1) }.
	self assert: (evaluation missesOf: result) size equals: 1.
	self assert:
		(evaluation report includesSubstring: '- Counter v1 to v2, `CounterTest>>#testReset`: message not understood, It fails')
]

{ #category : 'tests' }
BrkEvaluationTest >> testOpinion [

	| evaluation |
	evaluation := BrkEvaluation on: #(  ).
	#( #( 'patch' 'patch' 'agreed' ) #( 'patch' 'major' 'stricter' ) #( 'major' 'minor' 'looser' ) ) do: [ :each |
			self
				assert: (evaluation opinionOn: (self
							  resultFrom: each first
							  advice: each second
							  failures: #(  )
							  replays: #(  )))
				equals: each third ]
]

{ #category : 'tests' }
BrkEvaluationTest >> testPairWithoutTestsDoesNotCount [

	| result evaluation |
	result := self
		          resultFrom: 'patch'
		          advice: 'patch'
		          failures: #(  )
		          replays: #(  ).
	(result at: 'judge') at: 'passedBefore' put: 0.
	evaluation := BrkEvaluation on: { result }.
	self assertEmpty: evaluation counted.
	self assert: (evaluation report includesSubstring: '- Counter v1 to v2 on Pharo 13: No old test passes with the old code')
]
