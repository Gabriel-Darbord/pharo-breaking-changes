"
I load one package.
"
Class {
	#name : 'BaselineOfPlantedSmall',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfPlantedSmall',
	#package : 'BaselineOfPlantedSmall'
}

{ #category : 'baselines' }
BaselineOfPlantedSmall >> baseline: spec [
	"I stand for a version that needs a newer Pharo than any that exists."

	<baseline>
	SystemVersion current major < 99 ifTrue: [ self error: 'This version needs Pharo 99' ].
	spec for: #common do: [ spec package: 'Planted-Small' ]
]
