"
I am a test of the old version.
"
Class {
	#name : 'PltPostTest',
	#superclass : 'TestCase',
	#category : 'Planted-Core-Tests',
	#package : 'Planted-Core-Tests'
}

{ #category : 'tests' }
PltPostTest >> testSend [

	self assert: (PltPost new send: 'Hello' to: PltBinMock new) equals: 5
]

{ #category : 'tests' }
PltPostTest >> testSendAll [

	self assert: (PltPost new sendAll: #( 'Hello' 'You' ) to: PltBinMock new) equals: #( 5 3 )
]
