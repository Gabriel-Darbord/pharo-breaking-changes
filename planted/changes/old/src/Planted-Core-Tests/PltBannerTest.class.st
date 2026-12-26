"
I am a test of the old version.
"
Class {
	#name : 'PltBannerTest',
	#superclass : 'TestCase',
	#category : 'Planted-Core-Tests',
	#package : 'Planted-Core-Tests'
}

{ #category : 'tests' }
PltBannerTest >> testTitle [

	self assert: PltBanner new title equals: 'Title of PltBanner'
]

{ #category : 'tests' }
PltBannerTest >> testTitleOfPlacard [

	self assert: PltPlacard new title equals: 'Title of PltPlacard'
]
