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

	<baseline>
	spec for: #common do: [ spec package: 'Planted-Small' ]
]
