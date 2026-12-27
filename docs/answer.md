# The answer

`breaking-changes compare` prints the report. With `--output <folder>`, it writes
five files for each version of Pharo, in `<folder>/pharo-13` and so on.

| File | For |
| --- | --- |
| `report.md` | A person who decides about a release. |
| `report.json` | A program. |
| `changelog.md` | A draft for your changelog. |
| `moving.md` | A draft of the page *how to move to the new version*. |
| `rewrites.st` | A user of the project, who runs it on their own code. It makes the changes that Pharo can make alone. |

Read the drafts before you publish them. They say what changed, and not why.

## The version number

| The change has | Number |
| --- | --- |
| a certain break of something public | major |
| else a new public class or method, or a new deprecation | minor |
| else | patch |

Before `1.0.0`, a break asks only for a new second number, and all the rest only for
a new third number.

When the comparison is not complete, and no break is certain, there is no advice.

## `report.json`

| Field | Value |
| --- | --- |
| `old`, `new` | The names of the versions, as you gave them. |
| `complete` | `false` when a version did not load. |
| `level` | `major`, `minor`, `patch`, or `null` without advice. |
| `nextVersion` | The smallest honest number, or `null` when the old version has no number. |
| `breaks` | All breaks, see below. |
| `behaviour` | The changes of behaviour: `test`, `message`, `cause`. |
| `added` | The names of new public classes and methods. |
| `deprecated` | The names of what is newly deprecated. |
| `tests` | `passedBefore` is a number. `failedAfter` holds the failures, also those that a break explains. `unstable` holds the names of tests that were put aside. |
| `problems` | What the tool could not do, in sentences. |

A break has these fields. Some kinds add others, such as `class` and `selector`.

| Field | Value |
| --- | --- |
| `kind` | One of the [kinds](comparison.md#the-breaks). |
| `subject` | What the break is about, such as `Counter>>#reset`. |
| `text` | A sentence for a person. |
| `verdict` | `certain`, `possible` or `harmless`. |
| `public` | Whether it counts for the version number. |
| `why` | The reason why it is public, or why it is not. |
| `replacement` | What to use instead, or `null`. |
| `proof` | `code`, its `origin`, and the `message` of the new version. It is `null` without a proof. |

This prints the public breaks that are certain:

```sh
jq -r '.breaks[] | select(.public and .verdict == "certain") | .text' report.json
```

## `rewrites.st`

A user loads their project and your new version in one image, writes the names of
their packages in the script, and runs it:

```sh
pharo Pharo.image st --save --quit rewrites.st
```

The name of a message does not say which class gets it. So the script changes the
senders of a message only when no class of the image has a method of the old name.
Else it prints the senders, and the user reads them.
