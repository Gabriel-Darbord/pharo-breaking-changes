"
I get the same traits as `PltBanner`, and leave out one of the two methods.
"
Class {
	#name : 'PltPlacard',
	#superclass : 'Object',
	#traits : 'PltTitled + (PltDated - {#title})',
	#classTraits : 'PltTitled classTrait + PltDated classTrait',
	#category : 'Planted-Core',
	#package : 'Planted-Core'
}
