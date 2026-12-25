"
I am a script that changes the methods of a user, so that they work with the new version. It runs in any image that holds the code of the user and the new version, without this tool.

The name of a message does not say which class gets it. So the script changes the senders of a message only when no class of the image has a method of the old name. Else it prints the senders, for a person to read.

	(BrkRewriteScript for: check) contents
"
Class {
	#name : 'BrkRewriteScript',
	#superclass : 'BrkDocument',
	#category : 'BreakingChanges-Answer',
	#package : 'BreakingChanges',
	#tag : 'Answer'
}

{ #category : 'accessing' }
BrkRewriteScript >> fileName [

	^ 'rewrites.st'
]

{ #category : 'private' }
BrkRewriteScript >> literal: rules [
	"An array of arrays of strings. The script is a file, where an exclamation mark ends a piece of code."

	| text |
	text := String streamContents: [ :aStream |
			        aStream nextPutAll: '#('.
			        rules do: [ :rule |
					        aStream
						        lf;
						        nextPutAll: '	#( ';
						        print: rule pattern asString;
						        space;
						        print: rule newPattern asString;
						        nextPutAll: ' )' ].
			        aStream nextPutAll: ' )' ].
	^ text copyReplaceAll: '!' with: '!!'
]

{ #category : 'private' }
BrkRewriteScript >> template [

	^ '"Move your code from {1} to {2}.
1. Load your project and the new version in an image. Work on a copy, or commit first.
2. Write the names of your packages below.
3. Run this file: pharo Pharo.image st --save --quit rewrites.st"
| packages messages classes methods names write nameOf change |
packages := #( ''MyProject'' ).

"What is written before, and what is written now."
messages := {3}.
classes := {4}.

methods := packages flatCollect: [ :each |
	(Smalltalk packageOrganizer packageNamed: each) methods asArray ].
names := Set new.
Smalltalk globals allClassesAndTraits do: [ :each |
	names addAll: each selectors; addAll: each classSide selectors ].
write := [ :text | Stdio stdout nextPutAll: text; lf ].
nameOf := [ :method | method methodClass name , ''>>#'' , method selector ].
change := [ :method :rule |
	| rewriter |
	rewriter := OCParseTreeRewriter new replace: rule first with: rule second; yourself.
	(rewriter executeTree: (OCParser parseMethod: (method methodClass >> method selector) sourceCode)) ifTrue: [
		method methodClass compile: rewriter tree formattedCode.
		write value: ''Changed '' , (nameOf value: method) ] ].

messages do: [ :rule |
	| selector |
	selector := (OCParser parseRewriteExpression: rule first) selector.
	(methods select: [ :each | each messages includes: selector ]) do: [ :each |
		(names includes: selector)
			ifTrue: [ write value: ''Read '' , (nameOf value: each) , '': a class still has a method '' , selector ]
			ifFalse: [ change value: each value: rule ] ] ].
classes do: [ :rule |
	(Smalltalk globals includesKey: rule first asSymbol) ifFalse: [
		methods do: [ :each | change value: each value: rule ] ] ]
'
]

{ #category : 'writing' }
BrkRewriteScript >> writeContents [

	| rewrites |
	rewrites := check rewrites.
	stream nextPutAll: (self template format: {
				 check oldLabel.
				 check newLabel.
				 (self literal: (rewrites select: [ :each | each isMessage ])).
				 (self literal: (rewrites reject: [ :each | each isMessage ])) })
]
