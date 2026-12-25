# From Pharo

Load the project as the [front page](../README.md#load-it-in-an-image) says. The
image that you work in only reads files and starts other images. It does not load
the project that you compare.

```smalltalk
| stock workspace check |
"A virtual machine, and a clean image that is copied for each version."
stock := BrkImage
	vm: '/path/to/pharo'
	file: '/path/to/clean/Pharo.image' asFileReference.
workspace := BrkWorkspace
	folder: 'comparison' asFileReference
	stockImage: stock.
check := BrkCheck in: workspace.
check old: 'project-1.0' asFileReference label: 'v1.0.0'.
check new: 'project-1.1' asFileReference label: 'v1.1.0'.
check run.
check inspect
```

The inspector has three pages for a check: *Breaks*, *Report* and *Behaviour*.
Click on a break to see its proof.

A check also answers its parts:

```smalltalk
check certainBreaks.
check possibleBreaks.
check internalBreaks.
check behaviourChanges.
check advice level.          "#major"
check advice nextVersion.    "'v2.0.0'"
```

`BrkGitProject` writes a tag to a folder:

```smalltalk
(BrkGitProject in: 'my-project' asFileReference)
	export: 'v1.0.0'
	to: 'project-1.0' asFileReference
```

To compare the code only, without any image, use `BrkComparison`. It gives
candidates, and none of them is proven:

```smalltalk
(BrkComparison
	old: (BrkVersionReader readFolder: 'project-1.0' asFileReference)
	new: (BrkVersionReader readFolder: 'project-1.1' asFileReference)) breaks
```

The groups of the baseline are `Core`, `CommandLine`, `UI`, `default`, `Tests` and
`Evaluation`. The comment of `BaselineOfBreakingChanges` describes them.
