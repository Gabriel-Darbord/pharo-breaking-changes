# Planted changes

Three small projects, each in an old and a new version. They hold one change of
each kind that the tool looks for. Beside almost every change is its **twin**: a
change that looks the same, and breaks nothing. The tool must report the first
and must not report the twin.

```sh
scripts/planted.sh <output folder>
```

This compares each pair, and the breaks must be exactly those of the file
`expected.txt`. So a twin that is reported is a failure too.

## `changes`

| What changes | The break | The harmless twin |
| --- | --- | --- |
| A class is gone | `PltClock` | `PltCalendar` goes to another package. |
| A class gets another name | `PltBox` is now `PltCrate`. | `PltBag` is now `PltSack`, and the old name still works. |
| A trait becomes a class | `PltColored` | `PltSized` stays a trait, and gets one more method. |
| A class loses a trait | `PltLabel` loses `PltNamed`. | `PltTicket` gets it from its superclass. |
| A class leaves out a method of its trait | `PltBadge` leaves out `subtitle`, and no longer gives the second name `heading` to `title`. | `PltPoster` does the same, and writes both methods itself. |
| Two traits of a class have the same method | `PltBanner` also uses `PltDated`, and `title` now signals an error. | `PltPlacard` does the same, and leaves out one of the two methods. |
| A class loses its superclass | `PltQueue` is no longer an `OrderedCollection`. | `PltStack` has a new class in between. |
| A method is gone | `PltCounter>>#reset` | `PltCounter>>#increase` moves up to the superclass. |
| A method that Pharo also has is gone | | `PltCounter>>#printOn:`. Each object still has one. |
| A method is gone, and Pharo only asks for one | `PltHeap>>#do:` | `PltHeap>>#isEmpty`. Each collection still has one. |
| A method gets another name | `addOne` is now `increaseByOne`. | `clear` is deprecated, and says that `beZero` replaces it. |
| A method of the class side is gone | `PltCounter class>>#startingAt:` | `PltCounter class>>#zero` moves up. |
| An extension method is gone | `Integer>>#asPltCounter` | `Integer>>#pltDouble` goes to another package. |
| A private method is gone | | `PltCounter>>#forget` and `#initializeAt:` are only internal changes. |
| Each subclass must write a method | `PltShape>>#corners` had code. `#perimeter` is new, and is a possible break. | `PltShape>>#title` had no code, and now has some. `#isRound` is new and has code. |
| A new message to an object of the user | `PltPost>>#send:to:` now sends `open`. | `PltPost>>#sendAll:to:` now sends `close`, which such an object already knows. |
| A slot is gone | `owner` of `PltAccount` | `balance` moves up. No subclass uses `secret`, so it is internal. |
| A slot of the class side is gone | `registry` of `PltAccount class` | `lastNumber` moves up. |
| A class variable is gone | `Bank` of `PltAccount` | `Currency` moves up. |
| A pool is gone | `PltLimits` of `PltAccount` | `PltRates` moves up. |
| Another exception | `PltDoor>>#open` | `PltDoor>>#close` signals a subclass of the old exception. |
| Another number of values for a block | `PltShelf>>#booksDo:`. Its old test gets a `PltTallShelf`, a class that only the new version has. | `PltShelf>>#booksCollect:` gives the second value with `cull:cull:`. |
| Another result | `PltCounter>>#double`, seen by its old test | `PltCounter>>#triple` computes the same in another way. |
| A group is gone | `Extras` | `Small` stays, and loads the same through another group. |
| A package is gone | `Planted-Old` | `Planted-Print` is now a group with this name. |
| A group loads less | `All` without `Planted-Tools` | `default` loads the same as before, in another way. |
| Another version of a project | TinyLogger, which lost methods | Containers-Trie, which lost nothing. |

## `baseline`

The baseline has another name. `BaselineOfPlantedSmall` is gone.

## `load`

The new version does not load in any Pharo. This stands for a version of Pharo
that the project no longer supports. The twins are the two other projects: both
of their versions load.
