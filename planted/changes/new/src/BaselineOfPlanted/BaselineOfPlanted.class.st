"
I load a project with planted changes.
"
Class {
	#name : 'BaselineOfPlanted',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfPlanted',
	#package : 'BaselineOfPlanted'
}

{ #category : 'baselines' }
BaselineOfPlanted >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec
				baseline: 'TinyLogger' with: [ spec repository: 'github://jecisc/TinyLogger:v2.0.0/src' ];
				baseline: 'ContainersTrie' with: [ spec repository: 'github://pharo-containers/Containers-Trie:v1.0.1/src' ].
			spec
				package: 'Planted-Core' with: [ spec requires: #( 'TinyLogger' 'ContainersTrie' ) ];
				package: 'Planted-Extra' with: [ spec requires: 'Planted-Core' ];
				package: 'Planted-Printing';
				package: 'Planted-Tools';
				package: 'Planted-Core-Tests' with: [ spec requires: 'Planted-Core' ].
			spec
				group: 'default' with: #( 'All' 'Tests' 'Planted-Tools' );
				group: 'Core' with: #( 'Planted-Core' );
				group: 'All' with: #( 'Core' 'Planted-Extra' 'Planted-Print' );
				group: 'Planted-Print' with: #( 'Planted-Printing' );
				group: 'Small' with: #( 'Core' );
				group: 'Tests' with: #( 'Planted-Core-Tests' ) ]
]
