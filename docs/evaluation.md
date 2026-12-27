# How good is it?

The tool was run on pairs of neighbouring versions of public projects. Three judges
then checked its answers: the old tests of each project, the proofs in new images,
and the version number that the author chose. This page says how, and what the results
mean. The numbers themselves are in
[`evaluation/results.md`](../evaluation/results.md), which a script writes.

## The pairs

[`evaluation/pairs.json`](../evaluation/pairs.json) names them. The projects come
from the list of
[pharo-downstream](https://github.com/Gabriel-Darbord/pharo-downstream/tree/5eb427179982e2b8ed00f9e58ba1691772bd00f0).
A project was taken when it has version tags, keeps its code in the Tonel format,
and has tests. Each pair is two tags with no other version between them, and it runs
in a version of Pharo that both should support.

A pair counts when both versions load and at least one old test passes on the old
code. The results page lists the pairs that do not count, with the reason. They were
not taken away: a tool that cannot load your project is of no use to you.

**The tool was improved with most of these pairs.** When a judge found a mistake, the
tool was corrected. So the results for them are better than what a new project
would get. For this reason the last nine pairs of the file were added at the end:
the two newest version tags of more projects, chosen before their results were known.
[What they showed](#projects-that-the-tool-had-not-seen) is told below.

## First judge: the old tests

`BrkJudge` makes a third version from the files: the new code, with the old tests in
the place of the new ones. It shares the code that starts images and loads projects
with the tool, and nothing of the comparison.

1. It runs the old tests with the old code. A test that fails there does not count.
2. It runs them with the new code, and runs each failure again. A test that does not
   end in the same way twice does not count.
3. It finds the cause of each failure. Five causes are breaks, and the report must
   have them:
   - a class that the test uses is gone;
   - an object does not understand a message, and the old version understood it;
   - an object does not understand a message, and its class did not understand it in
     the old version either: the new code gives another object than before;
   - a method has another number of arguments;
   - the new code sends a message to an object of the tests, and this object does not
     know it.
4. All other failures are changes of behaviour. The report must not explain them with
   a break, and does not: it lists the tests.

A break that the report does not have counts as **missed**, and the results page names
the test and the cause.

Read the number of breaks found with care: a few pairs carry almost all of them. In
most pairs no old test breaks, because an author changes the tests that would.

### What the tool misses

The missed breaks all have the fifth cause. The tool compares classes and methods, one
by one. It does not know which object a method answers, so it cannot say that this
object is now of another class. It lists these tests as changes of behaviour, but it
names no break, and the advice does not count them.

- PCRE2 2.0 took another matcher as its default. A few old tests send it `getHandle`,
  which only the old default understands. Both classes are still there, and none of
  them lost a method.
- Stargate 12 needs a new entry in its configuration. A test reads a value that is not
  there, gets `nil`, and sends `asUrl` to it.

### What stays a change of behaviour

These failures were read by hand, because a missed break could hide there:

- Stargate 12 needs a new entry in its configuration. All the tests that start its
  server with the old configuration fail with `KeyNotFound`. Nothing is gone, so the
  tool cannot name a break. It tells the tests.
- Willow 16 writes other HTML and JavaScript, because it uses a new version of
  Seaside. The tests compare the text.
- Kepler 8 gave its notification system another name: `#EventNotificationSystem` in the
  place of `#EventNotificationSystemInterface`. A user looks the system up by this name,
  so this is a true break. But a name inside a method is only a value for the tool, and
  only the tests see that it changed.
- The other ones compare a value or a text that changed.

## Second judge: the proofs, run again

Each certain break has a proof: code that works with the old version and fails with
the new one. The evaluation makes two new images that do not hold the tool, loads one
version in each, and runs every proof again. One false proof would be a defect of the
tool, and the results page would name it.

Earlier runs found two, and the tool was corrected each time:

- The code of a proof asked a public server, which did not answer the second time.
  Since then, a proof cannot open a connection.
- The report said that Microdown 2.13.1 no longer loads in Pharo 15. In fact, neither
  version loads there when the clone of a dependency is already in the shared folder,
  and the old version had made that clone. Since then, a load that fails is tried again
  without the clones of other loads.

## Third judge: the authors

The advice of the tool is compared with the number that the author chose. An author is
not always right, so these pairs were read by hand, with the commits and the changelog.

### The tool is stricter

| Versions | Author, tool | What happened | Who seems right |
| --- | --- | --- | --- |
| Aconcagua 11.2.0 to 11.2.1 | patch, major | `BaseDimension class>>#named:symbol:` and three more are gone. This breaks tests of Aconcagua itself, and Chalten 11.0.0 no longer loads with it. | The tool |
| Fame 1.1.9 to 1.1.10 | patch, major | `msePrintOn:` became `famePrintOn:` in several classes, and a class is gone. | The tool |
| StateSpecs 5.0.2 to 5.0.3 | patch, major | A package with pages for an old inspector is gone from the baseline. A project that loads it by name fails. | The tool |
| ChatPharo 1.4.6 to 1.4.7 | patch, major | Methods of settings pages are gone, and many new methods came. | The tool about "not a patch". Few users call these pages. |
| Mustache 1.3 to 1.4 | minor, major | `mustacheDefaultWhenLookupFails` now takes an argument. A class that overrides the old one is no longer asked, and no error says so. | The tool |
| FastJava 4.2 to 4.3 | minor, major | A case can have several labels, so the accessor of the one label is gone. | The tool |
| FAST 3.0 to 3.1 | minor, major | The model was generated again, and many accessors are gone. | The tool, by the letter of the rule |
| XPath 2.2.0 to 2.3.0 | minor, major | The package for an old inspector is gone from the baseline, with its classes. | The tool |
| Containers-Stack 1.0 to 1.0.1 | patch, major | `ifEmpty:` and three more messages are gone from `CTStack`. This breaks four of its old tests. | The tool |
| Fame 1.1.10 to 1.2.0 | minor, major | `FMModelExporter>>#exportProperty:withAll:` is gone. Only the exporter called it. | The author |
| Ghost 7.0.0 to 7.0.1 | patch, major | `inspectorIcon` is gone, because the inspector of Pharo now asks for `inspectorIconName`. | The author |
| PCRE2 2.0 to 2.1, and 2.2.1 to 2.3.0 | minor, major | The nodes of the compiled pattern lost many methods. | The author. One line `internal` in the [settings](public.md#say-it-for-your-project) says it. |
| JRPC 4.0.1, Talents 4.0.1, PCRE2 2.2.1 | patch, minor | A correction brought new methods without the word `private`. | Both. The rule says minor, and the author thinks of the correction. |

So the tool is too strict mostly for one reason: it cannot know that a method is only
a step inside the project, when neither its protocol nor its package says so.

### The tool is looser

| Versions | Author, tool | What happened | Who seems right |
| --- | --- | --- | --- |
| Hyperspace 7.1.1 to 8.0.0 | major, minor | The project stopped to support Pharo 9. The tool sees this only when it also runs in that Pharo. | The author |
| MuTalk 2.6.0 to 3.0.3 | major, minor | Much new work. Only pages of the inspector are gone. | Both. A major number can also announce something. |
| Buoy 7.1 to 8.0 | major, minor | Large new parts, and nothing public is gone. | Both |
| Superluminal 7.1 to 7.2 | minor, patch | The keys of the cache changed. An old test fails, and the report lists it as a change of behaviour. | The author |
| OpenTelemetry 1.5 to 1.6 | minor, patch | Behaviour changed, and a comment says that a class is deprecated. The tool reads `deprecated:`, not the comments of classes. | The author |

A change of behaviour does not change the advice, so read that list before you choose
the number.

### They agree, for a reason worth telling

Willow 16, RenoirSt 9 and Boardwalk 8 lost little or nothing of their own code. Their
authors chose a major number because the project now loads Seaside 3.6. The tool says
major for the same reason: public classes and methods of Seaside are gone for the
users of these projects too.

## The noise

These are the pairs where the author chose a patch number and all old tests pass. A
break reported there can be noise, so each one was read:

- `GHTMinimalGhost>>#inspectorIcon` of Ghost 7.0.1: **noise**. The method was there for
  the inspector of Pharo, under a name that the tool did not know as one of its tools.
- `MDLMAListCompositionComponent` of MaterialDesignLite 2.4.3: possible, and **in part
  noise**. The superclass comes from another project, Magritte, and has another name in its new
  version. No method is lost.
- `gtInspectorIn:forFailedValidationOf:` in three classes of StateSpecs 5.0.3: **true, and
  of little weight**. The inspector that called them left Pharo long ago.
- The package `StateSpecs-GTTools` of StateSpecs 5.0.3: **a true break**. A baseline that
  names this package no longer loads.

The other pairs of this kind have no such break.

## Projects that the tool had not seen

These pairs changed nothing in the tool. A later review of the code did: the tool now
also compares class-side slots, the methods that a trait composition leaves out, and
methods that a superclass only asks for. All the pairs, these too, then ran again.

A second and a third review added the conflicts between traits. Each time, the
comparison read all the pairs again, and found the same candidates as before. Many of
these classes use several traits, and none has a conflict, so this kind of break is
shown only by the [planted changes](../planted/README.md).

- Boardwalk, Containers-Stack, Glorp, Matrix and XPath count. The four old tests that
  a break makes fail are all in Containers-Stack, and the report has their cause. All
  the certain breaks held when they ran again.
- CodeParadise and PolyMath do not load in the Pharo of the pair, already in their old
  version. The tool then lists only possible breaks, and says so.
- Teapot 2.6.0 loads in Pharo 13, and 2.7.0 does not: its baseline names its test
  package only for the versions up to Pharo 12. The report says that this version of
  Pharo is lost. The pair does not count for the old tests.
- TaskIt loads in Pharo 13, but all its tests already fail there with the old code. The
  test runner of Pharo says the same.

So the breaks that are reported were true here too. But four of nine projects could
not be judged by their tests. The most common limit of the tool is not a missed
break: it is a project that does not load, or does not work, in the Pharo at hand.

A tenth pair, OSSubprocess 2.0.1 to 20.0, was taken away after it ran. The tag `v20.0`
is a mistake for 2.0, and names an older commit than `v2.0.1`.

## Run it again

```sh
bin/breaking-changes install      # once for each version of Pharo in pairs.json
scripts/evaluate.sh <work folder>
```

The numbers can change without a change here: projects load the newest version of
the ones that they need, and those go on.
