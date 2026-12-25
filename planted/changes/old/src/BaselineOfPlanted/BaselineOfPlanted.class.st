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
				baseline: 'TinyLogger' with: [ spec repository: 'github://jecisc/TinyLogger:v1.4.0/src' ];
				baseline: 'ContainersTrie' with: [ spec repository: 'github://pharo-containers/Containers-Trie:v1.0.0/src' ].
			spec
				package: 'Planted-Core' with: [ spec requires: #( 'TinyLogger' 'ContainersTrie' ) ];
				package: 'Planted-Extra' with: [ spec requires: 'Planted-Core' ];
				package: 'Planted-Old';
				package: 'Planted-Print';
				package: 'Planted-Tools';
				package: 'Planted-Core-Tests' with: [ spec requires: 'Planted-Core' ].
			spec
				group: 'default' with: #( 'All' 'Tests' );
				group: 'All' with: #( 'Planted-Core' 'Planted-Extra' 'Planted-Old' 'Planted-Print' 'Planted-Tools' );
				group: 'Small' with: #( 'Planted-Core' );
				group: 'Extras' with: #( 'Planted-Extra' );
				group: 'Tests' with: #( 'Planted-Core-Tests' ) ]
]
