"
The project now sends a message to an object that a user made, and did not send it before. The class of a user that does not have this method no longer works.

Only an old test can find me: it holds such a class, for example a mock. My proof would need that class too, and the new version often has another one of the same name. So I stay possible, and I name the test.

	BrkMessageRequired from: aFailedTestResult

"
Class {
	#name : 'BrkMessageRequired',
	#superclass : 'BrkBreak',
	#instVars : [
		'selector',
		'receiver',
		'testName'
	],
	#category : 'BreakingChanges-Breaks',
	#package : 'BreakingChanges',
	#tag : 'Breaks'
}

{ #category : 'instance creation' }
BrkMessageRequired class >> from: aTestResult [

	^ self new setResult: aTestResult
]

{ #category : 'converting' }
BrkMessageRequired >> asJSON [

	^ super asJSON
		  at: 'class' put: receiver;
		  at: 'selector' put: selector;
		  at: 'test' put: testName;
		  yourself
]

{ #category : 'explaining' }
BrkMessageRequired >> explains: aTestResult [

	^ aTestResult receiver = receiver and: [ aTestResult selector = selector ]
]

{ #category : 'accessing' }
BrkMessageRequired >> kind [

	^ 'message-required'
]

{ #category : 'accessing' }
BrkMessageRequired >> sentence [

	^ 'The project now sends `#{1}` to objects of users that do not know it, such as `{2}` in the test `{3}`' format: {
			  selector.
			  receiver.
			  testName }
]

{ #category : 'initialization' }
BrkMessageRequired >> setResult: aTestResult [

	receiver := aTestResult receiver.
	selector := aTestResult selector.
	testName := aTestResult name.
	verdict := #possible
]

{ #category : 'accessing' }
BrkMessageRequired >> subject [

	^ receiver , '>>#' , selector
]

{ #category : 'visibility' }
BrkMessageRequired >> visibilityIn: someRules [

	^ BrkVisibility public: 'the tests of the old version give such an object to the project'
]
