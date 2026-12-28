# The command line

`bin/breaking-changes` is a shell script for macOS and Linux. It starts Pharo
images, which do the work.

## Install

```sh
bin/breaking-changes install        # downloads Pharo 13
bin/breaking-changes install 14     # adds Pharo 14
```

This needs `curl` and `unzip`. With an image and a virtual machine that you have,
nothing is downloaded. The image must be clean, and it is copied:

```sh
bin/breaking-changes install --vm /path/to/pharo --image /path/to/Pharo.image
```

All goes to the folder `local/` of this repository. To use another folder, set
the variable `BREAKING_CHANGES_LOCAL`. To remove the tool, delete the folder.

Do not choose a folder with a very long name. The virtual machine cannot load a
library whose name, with all its folders, has more than 255 characters. The
image then *does not start*.

The tool itself runs in the version that you installed first. To bring it up to date,
install this version again. Each comparison runs in **every** version that is
installed, unless `--pharo` chooses.

## Compare

```sh
breaking-changes compare                    # the last tag, and the files as they are
breaking-changes compare v1.2.0             # this tag, and the files as they are
breaking-changes compare v1.2.0 v1.3.0      # two tags
breaking-changes compare 4f049a6 main       # two commits
breaking-changes compare old-folder new-folder
```

Without a version, the old one is the last tag. When the commit itself has a tag, it
depends on your packages. If they changed since the commit, that tag is the old
version. If not, your files are the tagged version, and the tag before it is the old
one.

| Option | What it does |
| --- | --- |
| `--project <folder>` | The project, when you are not in its folder. |
| `--next <number>` | The number that you want to publish. The status is 1 when it promises too much. |
| `--allow <level>` | The same with `patch`, `minor` or `major`, when there is no number yet. |
| `--output <folder>` | Writes there the [files of the answer](answer.md), in one folder for each version of Pharo. |
| `--pharo <versions>` | Such as `13` or `13,14`. |
| `--baseline <name>` | When the project has several baselines, such as `Counter` for `BaselineOfCounter`. |
| `--groups <names>` | The groups to load, such as `Core,Tests`. |
| `--load-seconds <n>` | The time limit for one load. |
| `--test-seconds <n>` | The time limit for one run of the old tests. |

Without `--groups`, the tool loads the groups that the project names in its
`.smalltalk.ston`. When there are none, it takes the first of `CI`, `All`, `Tests`,
`Development` and similar names. The default group is loaded in any case. Give the
groups when the tests are in a group with another name: a break is easier to
prove when the tests are there.

## The exit status

| Status | Meaning |
| --- | --- |
| 0 | The version number is honest. |
| 1 | The version number promises too much, or does not come after the old one. |
| 2 | The comparison could not be done. |

The number comes from `--next`, or from the name of the new version when it is a
number. Versions come in the order of Semantic Versioning, and a `v` at the start does
not count: `1.4.0` does not come after `v1.4.0`, and `v2.0.0` comes after `v2.0.0-beta`.
Without a number and without `--allow`, the status is 1 when a break of
something public is certain.

Possible breaks and changes of behaviour do not change the status. A person must
read them.

With several versions of Pharo, the status is the highest one.

## Ready

```sh
breaking-changes ready moosetechnology/Moose v13.0.0
```

This says whether the new version selection of Metacello can choose the versions that
a project needs. With `--catalog`, it says so for a list of projects.
[Its own page](version-selection.md) has the options and the exit status. It needs
Pharo 15 or later, and uses the last version that is installed.

## What it does on your computer

- Your images do not change, and neither does your project: its files are copied.
- Two images of the project run at the same time at most. They are deleted at the
  end.
- Each script and each run of tests has a time limit.
- The other projects that yours needs are cloned once, in `local/clones`. Do not
  run two comparisons with the same `local` at the same time: they would change
  the same clones. A clone with changed files is deleted, and cloned again.
