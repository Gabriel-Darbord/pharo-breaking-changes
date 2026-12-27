"
My name was `BaselineOfPlantedSmall`.
"
Class {
	#name : 'BaselineOfPlantedTiny',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfPlantedTiny',
	#package : 'BaselineOfPlantedTiny'
}

{ #category : 'baselines' }
BaselineOfPlantedTiny >> baseline: spec [

	<baseline>
	spec for: #common do: [ spec package: 'Planted-Small' ]
]
