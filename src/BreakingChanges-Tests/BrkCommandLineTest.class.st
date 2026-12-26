"
I test the arguments and the exit status of the command. No image starts.
"
Class {
	#name : 'BrkCommandLineTest',
	#superclass : 'TestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'private' }
BrkCommandLineTest >> brokenCheck [

	^ (BrkPaperCheck
		   old: (BrkVersionBuilder new
				    class: #Counter;
				    version)
		   new: BrkVersionBuilder new version)
		  proveAll;
		  yourself
]

{ #category : 'private' }
BrkCommandLineTest >> levelFor: arguments [

	^ (BrkCommandLine with: arguments) promisedLevel
]

{ #category : 'private' }
BrkCommandLineTest >> statusOf: aCheck with: arguments [

	^ (BrkCommandLine with: arguments)
		  output: (WriteStream on: ByteArray new);
		  statusOf: aCheck
]

{ #category : 'tests' }
BrkCommandLineTest >> testNumberThatGoesBackIsNotHonest [

	| check |
	check := self brokenCheck.
	self assert: (self statusOf: check with: #( 'v1.4.0' '--next' 'v0.9.0' )) equals: 1.
	self assert: (self statusOf: check with: #( 'v1.4.0' '--next' 'v1.4.0' )) equals: 1.
	self assert: (self statusOf: check with: #( 'v1.4.0' 'v0.9.0' )) equals: 1.
	self assert: (self statusOf: check with: #( 'v1.4.0' '--next' 'v2.0.0' )) equals: 0.
	self assert: (self statusOf: check with: #( 'v1.4.0' 'v0.9.0' '--allow' 'major' )) equals: 0
]

{ #category : 'tests' }
BrkCommandLineTest >> testPromisedLevel [

	self assert: (self levelFor: #( 'v1.0.0' 'v1.0.1' )) equals: #patch.
	self assert: (self levelFor: #( 'v1.0.0' 'main' '--next' 'v1.1.0' )) equals: #minor.
	self assert: (self levelFor: #( 'v1.0.0' 'main' '--allow' 'major' )) equals: #major.
	self assert: (self levelFor: #( 'v1.0.0' 'main' )) isNil
]

{ #category : 'tests' }
BrkCommandLineTest >> testReadsArguments [

	| command |
	command := BrkCommandLine with: #( 'v1.0.0' '--project' 'code' 'v2.0.0' '--pharo' '13,14' ).
	self assert: command oldVersion equals: 'v1.0.0'.
	self assert: command newVersion equals: 'v2.0.0'.
	self assert: (command option: 'project' ifNone: [ nil ]) equals: 'code'
]

{ #category : 'tests' }
BrkCommandLineTest >> testRefusesWrongArguments [

	#( #( '--projet' 'code' ) #( 'v1' 'v2' 'v3' ) #( 'v1' '--output' ) ) do: [ :each |
		self should: [ BrkCommandLine with: each ] raise: BrkError ]
]

{ #category : 'tests' }
BrkCommandLineTest >> testSameNumberWrittenInAnotherWayIsNotHonest [

	| check |
	check := self brokenCheck.
	#( '1.4.1' 'V1.4.1' 'v1.4.1' 'v1.4.1.0' 'v1.4.1-beta' ) do: [ :each |
			self
				assert: (self statusOf: check with: {
							 'v1.4.1'.
							 '--next'.
							 each })
				equals: 1 ].
	self assert: (self statusOf: check with: #( '1.9.0' '--next' 'v2.0.0-beta' )) equals: 0
]

{ #category : 'tests' }
BrkCommandLineTest >> testStatus [

	| check |
	check := self brokenCheck.
	self assert: (self statusOf: check with: #( 'v1.0.0' 'v2.0.0' )) equals: 0.
	self assert: (self statusOf: check with: #( 'v1.0.0' 'v1.1.0' )) equals: 1.
	self assert: (self statusOf: check with: #( 'v1.0.0' 'main' )) equals: 1
]

{ #category : 'tests' }
BrkCommandLineTest >> testStatusWithoutBreaks [

	| version |
	version := BrkVersionBuilder new version.
	self assert: (self statusOf: (BrkPaperCheck old: version new: version) with: #( 'v1.0.0' 'main' )) equals: 0
]

{ #category : 'tests' }
BrkCommandLineTest >> testStatusWithoutComparison [

	| check |
	check := BrkPaperCheck old: BrkVersionBuilder new version new: BrkVersionBuilder new version.
	check old problem: 'It does not load'.
	self assert: (self statusOf: check with: #( 'v1.0.0' 'v2.0.0' )) equals: 2
]

{ #category : 'tests' }
BrkCommandLineTest >> testWrongLevelIsToldBeforeTheWork [

	self should: [ (BrkCommandLine with: #( 'v1.0.0' '--allow' 'small' )) run ] raise: BrkError.
	self should: [ (BrkCommandLine with: #( 'v1.0.0' '--next' 'soon' )) run ] raise: BrkError
]
