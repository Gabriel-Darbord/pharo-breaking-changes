Extension { #name : 'BrkBreak' }

{ #category : '*BreakingChanges-UI' }
BrkBreak >> inspectionProof: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Proof'>
	^ aBuilder newCode
		  text: self textOfProof;
		  beNotEditable;
		  yourself
]

{ #category : '*BreakingChanges-UI' }
BrkBreak >> textOfProof [

	proof ifNil: [ ^ '"No code shows this."' ].
	^ '"{1}.

This works with the old version. The new one says: {2}
It comes from {3}."

{4}' format: {
			  self sentence.
			  (proof message copyWithout: $").
			  proof origin.
			  proof code }
]
