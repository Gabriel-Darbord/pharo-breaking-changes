# Working on this project

## The packages

| Package | What it holds |
| --- | --- |
| `BreakingChanges` | The model, the comparison, the images, the proofs and the answer. Its tags name these parts. |
| `BreakingChanges-Worker` | The small class that goes into the image of a version, to ask what is there and to run tests. The proofs run without it. |
| `BreakingChanges-Resolver` | What goes into the image that resolves a project with the [new version selection](version-selection.md): the faults, the rules for their repairs, and the clones. |
| `BreakingChanges-CommandLine` | What `bin/breaking-changes` asks of the image. |
| `BreakingChanges-UI` | The pages of the inspector. |
| `BreakingChanges-Judge`, `BreakingChanges-Evaluation` | What [measured the tool](evaluation.md) on real projects. |
| `BreakingChanges-Tests` | The tests. They load no other project, and need no network. Those that need the new version selection are skipped before Pharo 15. |

`BrkCheck` is the place to begin to read. For the version selection, it is
`BrkReadyCheck`, and `BrkRepairFinder` has the rules.

## The checks

- The SUnit tests: load the group `Tests`, and run `BreakingChanges-Tests`.
- The [planted versions](../planted/README.md): `scripts/planted.sh <output folder>`.
  This runs the whole tool on two small versions with one change of each kind.
- `scripts/ready.sh <output folder>`: this checks three public projects with the new
  version selection, in Pharo 15.
- `scripts/evaluate.sh <work folder>`: this runs the tool and its judges on many
  public projects. It takes more than an hour, and no server runs it.

`ci.yml` runs the first two on Pharo 13 and 14, and `optional.yml` the first three on
Pharo 15, which is in development. No merge waits for the second one.

## Rules

- Change the code in an image and export it. Do not write the Tonel files by hand.
- The tool must work in every version of Pharo that the badge of the README names.
  So must the scripts that it writes for the images.
- A break is certain only with a proof. When you add a kind of break, plant it, with
  a harmless twin.
