Extension { #name : 'BrkCheck' }

{ #category : '*BreakingChanges-UI' }
BrkCheck >> inspectionBehaviour: aBuilder [

	<inspectorPresentationOrder: 2 title: 'Behaviour'>
	^ aBuilder newTable
		  addColumn: (SpStringTableColumn title: 'Old test' evaluated: [ :each | each name ]);
		  addColumn: (SpStringTableColumn title: 'With the new code' evaluated: [ :each | each message ]);
		  items: self behaviourChanges;
		  yourself
]

{ #category : '*BreakingChanges-UI' }
BrkCheck >> inspectionBreaks: aBuilder [
	"What is certain and public comes first."

	<inspectorPresentationOrder: 0 title: 'Breaks'>
	^ aBuilder newTable
		  addColumn: (SpStringTableColumn title: 'Verdict' evaluated: [ :each | each verdict asString ]) beNotExpandable;
		  addColumn: (SpStringTableColumn title: 'For users' evaluated: [ :each |
						   each isPublic
							   ifTrue: [ 'public' ]
							   ifFalse: [ 'internal' ] ]) beNotExpandable;
		  addColumn: (SpStringTableColumn title: 'What' evaluated: [ :each | each sentence copyWithout: $` ]);
		  items: self certainBreaks , self possibleBreaks , self internalBreaks;
		  yourself
]

{ #category : '*BreakingChanges-UI' }
BrkCheck >> inspectionReport: aBuilder [

	<inspectorPresentationOrder: 1 title: 'Report'>
	^ aBuilder newText
		  text: (BrkReport for: self) contents;
		  beNotEditable;
		  yourself
]
