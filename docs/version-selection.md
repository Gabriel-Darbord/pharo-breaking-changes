# Is a project ready for the new version selection?

[A change of Metacello](https://github.com/pharo-project/pharo/pull/20495) in
Pharo 15 chooses the versions of the projects that yours needs. When a baseline
asks for `v1.2.0`, it takes the newest version that begins with `v1`. So each
baseline must ask for a version. A branch, or an address without a version, is an
error.

The command `ready` says whether a project resolves so, and what repairs it when it
does not:

```sh
bin/breaking-changes install 15
bin/breaking-changes ready moosetechnology/Moose v13.0.0
```

The project must be on GitHub. Without a version, the newest one is checked. Tags
with the usual spelling, such as `v1.2.0`, count first. Then come `1.2.0` and `1.2`. A
version such as `v2.0.0-beta` counts only when there is no other.

## What it says

For each cause, the page has:

- the versions that lead to it, from your project to the one with the fault;
- the line of the baseline that causes it, with a link to it;
- the repair, and the repository where to make it.

This part of an answer is about XMLParser:

````markdown
- Name not found: Tools in baseline [BaselineOfOrderPreservingDictionary] in OrderPreservingDictionary v1.6.2.
  - Found by this way: XMLParser v3.6.3 > XMLWriter v3.1.3.
  - `v1.6.2` of OrderPreservingDictionary removed the group `Tools`, which `v1.6.1` has. […]
  - **Repair in pharo-contributions/OrderPreservingDictionary v1.6.2:** Publish `v1.6.3` with the group `Tools`, as `v1.6.1` has it.
````

| Option | What it does |
| --- | --- |
| `--baseline <name>` | When the project has several baselines. Else the one with the name of the repository is checked, or the one with the shortest name. |
| `--groups <names>` | The groups to resolve, such as `Core,Tests`. Else the default one. |
| `--seconds <n>` | The time limit for the project. |
| `--output <folder>` | Writes there the page `ready.md`, and `ready.json` for a program. |

The exit status is 0 when the project resolves, 1 when it does not, and 2 when the
check could not be done.

## Many projects

```sh
bin/breaking-changes ready --catalog projects.txt --output answers
bin/breaking-changes ready --catalog https://guillep.github.io/pharo-catalog/catalog.json --output answers
```

The list is a file or an address. It has one project on each line, with its version
when it is not the newest one:

```text
# the projects of my team
moosetechnology/Moose v13.0.0
pharo-contributions/XML-XMLParser
```

One project can be there several times, with different versions. Each version is then
checked, and the report writes it beside the name of the project.

The list can also be the JSON of
[pharo-catalog](https://github.com/guillep/pharo-catalog).

| Option | What it does |
| --- | --- |
| `--jobs <n>` | How many projects are resolved at the same time. Else 3. |
| `--seconds <n>` | The time limit for each project. |

- The projects that others need are checked first. The tool reads this in the
  baselines.
- Each project has a process of its own. One that fails, or that does not end, is in
  the part *Not checked* of the report, with the reason. The others continue.
- The report begins with the repairs. The first ones help the most projects. For the
  same number of projects, the ones that are enough alone come first.
- When a person must decide, the report also has the words of the resolver, and the line
  of the baseline when the tool finds it.
- Every list of the report has a fixed order, and only the day is written. So two runs
  on the same day give the same report, when nobody published anything between them.

[Which projects are ready?](ready-projects.md) is the page `ready.md` of the second
command, as it was written. Its first lines say the day and the version of Pharo. To
renew it, run the command again and copy the page there.

The exit status is 0 when the list was checked, and 2 when it could not be. A project
that is not ready is an answer, and not a failure.

## How a repair is chosen

The resolver is the one of Pharo. This tool decides no version. It reads the errors
of the resolver, and has one rule for each kind:

| The error | The repair |
| --- | --- |
| A baseline asks for a branch, for no version, or for a version that does not exist. | Name the newest version, with the first number that the line already has, as in `3.5.x`, or that the other baselines use. |
| The repository has no version at all. | Publish a first one, then name it. |
| Two baselines ask for versions with different first numbers. | Ask for the highest one everywhere. |
| A baseline asks for a group that the chosen version does not have. | Publish the next version with this group, when an older version with the same first number has it. Else ask for the next first number whose newest version has it. |
| Any other one, such as a baseline that does not run. | A person must decide. The page says where to begin. |

When the default branch goes on from the newest version, and already has the repair,
the answer is to publish it.

An error hides what is behind it: the resolver does not read what that project needs.
So the tool does as if the repair was made, and resolves again, until no error is
left or no rule can help. Nothing is written in the repositories. The page says when
the project *resolves once the repairs are made*, because this was tried.

- A repair can replace a version that had faults of its own. When the project resolves
  in the end, the page has only the faults of the versions that are still read.
- To give a group back, the tool adds it to the newest baseline. The group gets what the
  older version put in it, without the packages that are no longer there.

## What it does not say

- A project that resolves can still fail to load, or work badly with the version that
  was chosen. The tool loads no package. Run the tests of your project after a repair.
- The repairs are the ones of a machine. When two first numbers are in conflict, the
  older project can need more than another number.
- A Pharo image already holds some projects at no version, such as Spec or Roassal.
  The resolver then refuses to load a version of them. This is a fault of the image,
  so it is in a part of its own, and the project is still *ready*.
- The baselines are run, because this is how the resolver reads them. Do not check a
  project that you do not trust.

The clones of the repositories are in `local/ready-clones`. Each run brings them up
to date: their branches, their tags, and which branch is the default one.
