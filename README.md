# pharo-breaking-changes

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/Pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-breaking-changes/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-breaking-changes/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

Say what a new version of a Pharo project breaks for its users, and prove it
with code that runs.

You give two versions of a project: two tags, two commits or two folders. The
tool loads each one in a Pharo image of its own. For each thing that is gone, it
writes a few lines of code that work with the old version and fail with the new
one. Then it says which version number is honest: major, minor or patch.

## An example

You need Git and `curl`, on macOS or Linux.

```sh
git clone https://github.com/Gabriel-Darbord/pharo-breaking-changes.git
cd pharo-breaking-changes
bin/breaking-changes install
bin/breaking-changes compare planted/changes/old planted/changes/new
```

`install` downloads a Pharo and puts the tool in it. Your own images do not
change. The report begins so, and goes on with the other breaks:

````markdown
# From planted/changes/old to planted/changes/new

**This is a major change**, because 19 breaks of something public are certain.

## Certain breaks

The code under each of them works with the old version and fails with the new one.

- `PltDoor>>#open` no longer signals `PltDoorLocked`. It signals `PltDoorError`.

  ```smalltalk
  self assert: ([ PltDoor new open. false ] on: PltDoorLocked do: [ :error | error return: true ])
  ```

  The new version says: `PltDoorError: locked`. The code comes from the test `PltDoorTest>>#testOpen`.
````

In your own project, compare the last tag with your files as they are now:

```sh
cd my-project
/path/to/pharo-breaking-changes/bin/breaking-changes compare --next v2.1.0
```

The exit status is 1 when the number `v2.1.0` promises too much.

## What it gives

- **Certain breaks**, each with its proof. A break without a proof is in another
  list, with the title *Possible breaks*.
- **Changes of behaviour**: the old tests that fail with the new code, when no
  break of the report explains it.
- **The smallest honest version number**, by the rules of
  [Semantic Versioning](https://semver.org).
- **Drafts**: an entry for the changelog, a page that says how to move to the new
  version, and a script that makes in the code of a user the changes that Pharo
  can make alone.
- **The answer for a program**: a JSON file and an exit status.

It looks at classes, traits, methods, extension methods, superclasses, variables,
slots, exceptions, values given to blocks, the names and groups of the baseline,
the other projects that come with this one, and the versions of Pharo that still
load it. [What is compared](docs/comparison.md) describes each one.

## Can Metacello choose the versions of your project?

The next version of Metacello takes the newest release of each project that yours
needs, and asks every baseline to name a version. This command says whether a project
is ready for it. When it is not, it shows the line that is the cause, and the repair:

```sh
bin/breaking-changes install 15
bin/breaking-changes ready moosetechnology/Moose v13.0.0
```

It can also check a list of projects. [The answer for the projects of
pharo-catalog](docs/ready-projects.md) gives the repairs that help the most projects
first. [Is a project ready for the new version selection?](docs/version-selection.md)
says how it works, and what it cannot see.

## Use it in GitHub Actions

This workflow fails when a pull request breaks something that is public. It
writes no comment.

```yaml
name: Breaking changes
on: pull_request
permissions:
  contents: read
jobs:
  compare:
    uses: Gabriel-Darbord/pharo-breaking-changes/.github/workflows/breaking-changes.yml@main
    with:
      allow: minor
```

[In GitHub Actions](docs/github-actions.md) has the other choices.

## Load it in an image

```smalltalk
Metacello new
	baseline: 'BreakingChanges';
	repository: 'github://Gabriel-Darbord/pharo-breaking-changes:main/src';
	load
```

Inspect a `BrkCheck` to see the breaks, the report and the behaviour in pages of
the inspector. [From Pharo](docs/library.md) shows how to make one.

## What it does not do

- It does not find every break. A method that now answers another value is seen
  only when an old test, or a proof, meets it.
- It reads only Tonel. A project in FileTree is refused.
- It needs a baseline, and two versions that load in the same version of Pharo.
  When one of them does not load, it can only list possible breaks.
- It runs the code and the tests of the project, with your rights. Do not compare
  a project that you do not trust.
- There is no rule in Pharo that says what is public. The tool has
  [rules of its own](docs/public.md), and your project can correct them.
- `install` was not tried on Windows.

[How good is it?](docs/evaluation.md) shows what it found and missed in public
projects.

## Other tools

| Tool | What it is good for |
| --- | --- |
| [ConsultingDetective](https://github.com/olekscode/ConsultingDetective) | Lists the public methods that are gone, in a window, and recommends what to call instead. It reads the code and runs none of it. Its last change is of 2021, and it does not load in Pharo 13. |
| [DepMiner](https://github.com/olekscode/DepMiner) | Finds in the commits of a project which call took the place of another. It writes the `deprecated:transformWith:` that the author forgot. |
| [Clio](https://github.com/olekscode/Clio) | Explores the history of a project: which classes and methods it had at one commit. |
| [pharo-downstream](https://github.com/Gabriel-Darbord/pharo-downstream) | Says which public projects a change of *Pharo* breaks. It runs the tests of other projects. This tool needs only the project itself. |
| [API-Browser](https://github.com/moosetechnology/API-Browser) | Shows which part of a system another system uses. |
| [cargo-semver-checks](https://github.com/obi1kenobi/cargo-semver-checks), [Roseau](https://github.com/alien-tools/roseau) | Ask the same question for Rust and for Java. There the compiler knows the types, so reading the code is enough. In Pharo it is not, so this tool runs code. |

This project takes ideas from the work of Oleksandr Zaitsev: his thesis
*Data Mining-based Tools to Support Library Update* (University of Lille, 2022),
DepMiner, and [VisibilityDeductor](https://github.com/olekscode/VisibilityDeductor).
[What is compared](docs/comparison.md#what-to-use-instead) and
[What is public](docs/public.md) say which ones. No code was copied.

## Documentation

- [The command line](docs/command-line.md)
- [What is compared, and how a break is proven](docs/comparison.md)
- [What is public](docs/public.md)
- [The answer: report, JSON and drafts](docs/answer.md)
- [Is a project ready for the new version selection?](docs/version-selection.md)
- [Which projects are ready for it?](docs/ready-projects.md)
- [In GitHub Actions](docs/github-actions.md)
- [From Pharo](docs/library.md)
- [How good is it?](docs/evaluation.md)
- [Working on this project](docs/development.md)
- [Changelog](CHANGELOG.md)

## License

[MIT](LICENSE)
