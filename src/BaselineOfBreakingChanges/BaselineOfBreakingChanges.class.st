"
I say how to load the project:

	Metacello new
		baseline: 'BreakingChanges';
		repository: 'github://Gabriel-Darbord/pharo-breaking-changes:main/src';
		load

My groups are:

- `Core`: the comparison and its answer.
- `CommandLine`: `Core`, and what the script `bin/breaking-changes` asks of the image.
- `UI`: `Core`, and its pages in the inspector.
- `default`: all of these.
- `Tests`: the tests, with what they load.
- `Evaluation`: the judges that measured the tool on real projects. No user needs them.
"
Class {
	#name : 'BaselineOfBreakingChanges',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfBreakingChanges',
	#package : 'BaselineOfBreakingChanges'
}

{ #category : 'baselines' }
BaselineOfBreakingChanges >> baseline: spec [

	<baseline>
	spec for: #common do: [
		spec
			package: 'BreakingChanges-Worker';
			package: 'BreakingChanges-Resolver';
			package: 'BreakingChanges' with: [ spec requires: #( 'BreakingChanges-Worker' 'BreakingChanges-Resolver' ) ];
			package: 'BreakingChanges-CommandLine' with: [ spec requires: 'BreakingChanges' ];
			package: 'BreakingChanges-UI' with: [ spec requires: 'BreakingChanges' ];
			package: 'BreakingChanges-Judge';
			package: 'BreakingChanges-Evaluation' with: [ spec requires: #( 'BreakingChanges' 'BreakingChanges-Judge' ) ];
			package: 'BreakingChanges-Tests'
			with: [ spec requires: #( 'BreakingChanges-CommandLine' 'BreakingChanges-UI' 'BreakingChanges-Evaluation' ) ].
		spec
			group: 'Core' with: #( 'BreakingChanges' );
			group: 'CommandLine' with: #( 'Core' 'BreakingChanges-CommandLine' );
			group: 'UI' with: #( 'Core' 'BreakingChanges-UI' );
			group: 'default' with: #( 'CommandLine' 'UI' );
			group: 'Evaluation' with: #( 'Core' 'BreakingChanges-Evaluation' );
			group: 'Tests' with: #( 'default' 'Evaluation' 'BreakingChanges-Tests' ) ]
]
