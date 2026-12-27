"
I test how the judge names the cause of a failure and looks for it in the answer of the tool.
"
Class {
	#name : 'BrkJudgeTest',
	#superclass : 'TestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'private' }
BrkJudgeTest >> break: associations [

	^ ({ ('verdict' -> 'certain') } , associations) asDictionary
]

{ #category : 'private' }
BrkJudgeTest >> find: aCause among: breaks [

	^ (BrkJudge new setAnswer: { ('breaks' -> breaks) } asDictionary) isFound: aCause asDictionary
]

{ #category : 'tests' }
BrkJudgeTest >> testBehaviourIsNotLookedFor [

	self assert: (self find: { ('kind' -> 'behaviour') } among: #(  )) isNil
]

{ #category : 'tests' }
BrkJudgeTest >> testHarmlessBreakIsNoAnswer [

	self deny: (self
			 find: {
					 ('kind' -> 'missing class').
					 ('class' -> 'Clock') }
			 among: { {
					 ('verdict' -> 'harmless').
					 ('kind' -> 'class-removed').
					 ('class' -> 'Clock') } asDictionary })
]

{ #category : 'tests' }
BrkJudgeTest >> testMessageNotUnderstood [

	| cause |
	cause := {
		         ('kind' -> 'message not understood').
		         ('class' -> 'BigCounter').
		         ('selector' -> 'add:').
		         ('ancestors' -> #( 'BigCounter' 'Counter' 'Object' )) }.
	self assert: (self find: cause among: { (self break: {
					  ('kind' -> 'method-removed').
					  ('class' -> 'Counter').
					  ('selector' -> 'add:') }) }).
	self assert: (self find: cause among: { (self break: {
					  ('kind' -> 'dependency-changed').
					  ('lost' -> #( 'Counter>>#add:' )) }) }).
	self assert: (self find: cause among: { (self break: {
					  ('kind' -> 'ancestor-lost').
					  ('class' -> 'BigCounter').
					  ('lost' -> #( 'add:' )) }) }).
	self deny: (self find: cause among: { (self break: {
					  ('kind' -> 'method-removed').
					  ('class' -> 'Clock').
					  ('selector' -> 'add:') }) }).
	self deny: (self find: cause among: { (self break: {
					  ('kind' -> 'method-removed').
					  ('class' -> 'Counter').
					  ('selector' -> 'drop') }) })
]

{ #category : 'tests' }
BrkJudgeTest >> testMessageThatTheOldVersionDidNotUnderstandEither [
	"The new version has another object there. The report must name it, so it counts as missed. Nil would mean that nobody looked for it."

	| failure cause |
	failure := {
		           ('exception' -> 'MessageNotUnderstood').
		           ('receiver' -> 'FastCounter').
		           ('selector' -> 'handle').
		           ('undeclared' -> #(  )) } asDictionary.
	cause := BrkJudge new causeOf: failure knowing: { {
			         ('class' -> 'FastCounter').
			         ('selector' -> 'handle').
			         ('exists' -> false) } asDictionary }.
	self assert: (cause at: 'kind') equals: 'message never understood'.
	self assert: (self find: cause associations among: #(  )) isNotNil.
	self deny: (self find: cause associations among: #(  )).
	self assert: (self find: cause associations among: { (self break: {
					  ('kind' -> 'method-removed').
					  ('class' -> 'FastCounter').
					  ('selector' -> 'handle') }) })
]

{ #category : 'tests' }
BrkJudgeTest >> testMissingClass [

	| cause |
	cause := {
		         ('kind' -> 'missing class').
		         ('class' -> 'Clock') }.
	self assert: (self find: cause among: { (self break: {
					  ('kind' -> 'class-removed').
					  ('class' -> 'Clock') }) }).
	self assert: (self find: cause among: { (self break: {
					  ('kind' -> 'dependency-changed').
					  ('lost' -> #( 'Clock' )) }) }).
	self deny: (self find: cause among: { (self break: {
					  ('kind' -> 'class-removed').
					  ('class' -> 'Counter') }) })
]

{ #category : 'tests' }
BrkJudgeTest >> testNewMessage [

	| cause |
	cause := {
		         ('kind' -> 'new message').
		         ('class' -> 'CounterMock').
		         ('selector' -> 'reset') }.
	self assert: (self find: cause among: { (self break: {
					  ('kind' -> 'message-required').
					  ('selector' -> 'reset') }) }).
	self deny: (self find: cause among: { (self break: {
					  ('kind' -> 'message-required').
					  ('selector' -> 'add') }) }).
	self deny: (self find: cause among: { (self break: {
					  ('kind' -> 'method-removed').
					  ('class' -> 'Counter').
					  ('selector' -> 'reset') }) })
]

{ #category : 'tests' }
BrkJudgeTest >> testNumberOfArguments [

	| cause |
	cause := {
		         ('kind' -> 'number of arguments').
		         ('stack' -> #( 'BlockClosure>>#numArgsError:' 'Counter>>#do:' )) }.
	self assert: (self find: cause among: { (self break: {
					  ('kind' -> 'block-arguments-changed').
					  ('class' -> 'Counter').
					  ('selector' -> 'do:') }) }).
	self deny: (self find: cause among: { (self break: {
					  ('kind' -> 'block-arguments-changed').
					  ('class' -> 'Counter').
					  ('selector' -> 'collect:') }) })
]
