"
I test the arguments and the exit status of the command `ready`. No image starts.
"
Class {
	#name : 'BrkReadyCommandLineTest',
	#superclass : 'TestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'tests' }
BrkReadyCommandLineTest >> testReadsArguments [

	| project |
	project := (BrkReadyCommandLine with: #( 'o/a' 'v1.0.0' '--baseline' 'BaselineOfB' '--groups' 'Core,Tests' )) project.
	self assert: project label equals: 'o/a v1.0.0'.
	self assert: project baselineName equals: 'B'.
	self assert: (project job at: 'groups') equals: #( 'Core' 'Tests' ).
	self assert: (BrkReadyCommandLine with: #( 'o/a' )) project version isNil
]

{ #category : 'tests' }
BrkReadyCommandLineTest >> testReadsTheListOfProjects [

	| file |
	file := FileLocator temp asFileReference / ('breaking-changes-test-' , UUID new asString36).
	[
		file writeStreamDo: [ :stream | stream nextPutAll: 'o/a v1.0.0' ].
		self assert: (BrkReadyCommandLine new catalogAt: file fullName) projects size equals: 1.
		#( #( 'o/a' ) #( '--groups' 'Core' ) #( '--baseline' 'A' ) ) do: [ :each |
			self should: [ (BrkReadyCommandLine with: each) catalogAt: file fullName ] raise: BrkError ] ] ensure: [ file ensureDelete ].
	self should: [ BrkReadyCommandLine new catalogAt: file fullName ] raise: BrkError
]

{ #category : 'tests' }
BrkReadyCommandLineTest >> testRefusesWrongArguments [

	#( #(  ) #( 'Moose' ) ) do: [ :each | self should: [ (BrkReadyCommandLine with: each) project ] raise: BrkError ].
	#( #( 'o/a' 'v1.0.0' 'v2.0.0' ) #( 'o/a' '--next' 'v1.0.0' ) ) do: [ :each |
		self should: [ BrkReadyCommandLine with: each ] raise: BrkError ].
	#( 'soon' '0' '-3' '' ) do: [ :each |
		self
			should: [
				(BrkReadyCommandLine with: {
					 'o/a'.
					 '--seconds'.
					 each }) numberOf: 'seconds' ifNone: 300 ]
			raise: BrkError ]
]

{ #category : 'tests' }
BrkReadyCommandLineTest >> testStatus [

	| paper command project |
	paper := BrkPaperAnswer new.
	command := BrkReadyCommandLine with: #(  ).
	self assert: (command statusOf: (paper projectNamed: 'o/a' with: #(  ))) equals: 0.
	self assert: (command statusOf: (paper projectNamed: 'o/a' with: { (paper faultIn: 'o/a' at: 'v1.0.0') })) equals: 1.
	project := BrkReadyProject named: 'o/a'.
	self assert: (command statusOf: project) equals: 1.
	project problem: 'The image ended'.
	self assert: (command statusOf: project) equals: 2
]
