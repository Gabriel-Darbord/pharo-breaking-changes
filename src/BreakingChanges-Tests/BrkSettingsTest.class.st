"
I test what a project says about itself in the file `.breaking-changes.ston`.
"
Class {
	#name : 'BrkSettingsTest',
	#superclass : 'TestCase',
	#category : 'BreakingChanges-Tests',
	#package : 'BreakingChanges-Tests'
}

{ #category : 'tests' }
BrkSettingsTest >> testNamesWithStars [

	| settings |
	settings := BrkSettings from: { ('internal' -> #( 'Counter-Core' '*>>#basic*' 'Tally*' )) } asDictionary.
	self assert: (settings isInternal: #( 'Counter-Core' 'Counter' )).
	self assert: (settings isInternal: #( 'Counter' 'Counter>>#basicAdd:' )).
	self assert: (settings isInternal: #( 'TallyMarks' )).
	self deny: (settings isInternal: #( 'Counter' 'Counter>>#add:' )).
	self deny: (settings isPublic: #( 'TallyMarks' ))
]

{ #category : 'tests' }
BrkSettingsTest >> testReadsTheFileOfTheProject [

	| folder settings |
	folder := FileSystem memory root.
	folder / BrkSettings fileName writeStreamDo: [ :stream |
		stream nextPutAll: '{ ''baseline'' : ''Counter'', ''groups'' : [ ''Core'' ] }' ].
	settings := BrkSettings readFolder: folder.
	self assert: settings baselineName equals: 'Counter'.
	self assert: settings groups equals: #( 'Core' )
]

{ #category : 'tests' }
BrkSettingsTest >> testWithoutFile [

	| settings |
	settings := BrkSettings readFolder: FileSystem memory root.
	self assert: settings baselineName isNil.
	self deny: (settings isInternal: #( 'Counter' ))
]

{ #category : 'tests' }
BrkSettingsTest >> testWrongFileIsTold [

	| folder |
	folder := FileSystem memory root.
	folder / BrkSettings fileName writeStreamDo: [ :stream | stream nextPutAll: '{ ''groups'' : ' ].
	self should: [ BrkSettings readFolder: folder ] raise: BrkError
]
