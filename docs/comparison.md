# What is compared

## The steps

1. **Two folders.** Two tags or commits are written to two folders. Your checkout
   does not change.
2. **Two images.** Each version is loaded with Metacello in a new image.
3. **Candidates.** The tool reads the Tonel files of the packages that Pharo
   loaded, and lists all that is gone or changed. This list is too long on
   purpose.
4. **Public or not.** [Rules](public.md) say what a user can count on.
5. **Proofs.** Code runs on both versions and decides about each candidate.
6. **The old tests** run with the new code.

## The breaks

| Kind | When |
| --- | --- |
| `class-removed` | A class or a trait is gone, or has another name. |
| `type-changed` | A class became a trait, or a trait became a class. |
| `ancestor-lost` | A class no longer inherits from a class, or no longer uses a trait. |
| `method-removed` | Objects of a class no longer understand a message. This is also so when the method has another number of arguments, when the class leaves it out of a trait (`TCount - {#reset}`), and when it no longer gives it a second name (`TCount @ {#size->#count}`). Extension methods and methods of the class side count too. |
| `method-abstract` | A method had code, and now each subclass must write it. Or a new method that each subclass must write came into a class. |
| `trait-conflict` | A method did something, and now only signals an error, because two traits of the class have a method of that name (`TCount + TClock`). It is no break when the class leaves out one of the two, writes the method itself, or names the trait to prefer with `withPrecedenceOf:`. |
| `message-required` | The project now sends a message to an object that a user made, and this object does not know it. Only an old test can show this: it holds such an object, for example a mock. |
| `slot-removed`, `class-slot-removed`, `class-variable-removed`, `pool-removed` | A subclass of a user can no longer read the variable. |
| `exception-changed` | A method signals another exception, and a handler of the old one does not catch it. |
| `block-arguments-changed` | A method gives another number of values to a block. |
| `baseline-removed`, `baseline-group-removed`, `baseline-package-removed` | A name that the baseline of a user can ask for is gone. |
| `baseline-group-reduced` | A group no longer loads one of its packages, which is still there. |
| `dependency-changed` | Another project comes in another version, or no longer comes, and classes or methods went away with that. |
| `pharo-version-dropped` | The old version loads in this version of Pharo, and the new one does not. |

Parentheses change what a class gets from its traits, and the tool follows Pharo in
this. In `TCount + (TClock - {#reset})`, two methods of the same name are a conflict. In
`TCount + TClock - {#reset}`, Pharo looks for no conflict and takes the method of the
first trait.

The tool reads only the packages of your project. When a class now leaves out a
method of a trait that comes from Pharo or from another project, or uses such a trait
whose methods conflict with others, only an old test can show it.

These changes are **no break**, and the tool does not report them:

- A method or a slot that moved up to a superclass. Objects still have it.
- A method that is gone from the project, when Pharo has the same one. It is a break
  when the one of Pharo only says that a subclass must write it, as `Collection>>#do:`
  does.
- A class that moved to another package of the same group.
- A class or a method that is deprecated and still works. It is in the list
  *Newly deprecated*.
- An exception that became a subclass of the old one. The old handler catches it.
- A block that gets one more value through `cull:`.
- Another project that comes in another version, when nothing public is gone.

The folder [`planted`](../planted/README.md) holds one change of each kind, with
a harmless change beside it.

## The proof

A break is **certain** when a few lines of code work with the old version and fail
with the new one. Each run has a new process, in an image that does not hold the
tool. The error must also be the one that the break explains: a script that
fails for another reason proves nothing.

Some errors do not say which method they come from. The error of a trait conflict is
the same for each class, and so is the one of a block with a wrong number of
arguments. Then the changed method must also be on the stack of the run, on an object
of the class of the break, or of a class that inherits from it in one of the two
versions. The same rule decides whether a break is the cause of an old test that fails.

The code comes from a real use when there is one: a test of the old version, an
example, a comment or the documentation. The tool takes the call, and the few
statements before it that it needs. Without a use, the tool asks a question,
such as `self assert: (Counter canUnderstand: #reset)`.

A proof uses no network. A call that opens a connection is not taken: it would be
true only as long as a server answers.

The other verdicts are:

- **possible**: no code of its own could show it;
- **harmless**: the code works with both versions. The report only counts these.

When one of the versions does not load, nothing can run. All breaks in the code are
then possible, and the lost load itself is the only certain one. An error of the
network makes a lost load only possible.

The loads share the clones of the other projects. A load that fails is tried again
without them, because a clone that is already there can be the cause of the failure.

## What to use instead

For a method or a class that is gone, the tool looks for a replacement, in this
order:

1. What the author wrote, in `deprecated:transformWith:` or in the text of
   `deprecated:`.
2. A new method of the same class with the same body, or a new class that shares
   at least half of its methods.
3. What the project did in its own methods, when they stopped to call one message
   and began to call another one.

The third idea, and its limits, come from DepMiner, by Oleksandr Zaitsev.

A replacement that Pharo can write alone goes into the script `rewrites.st`. A
break with a replacement is still a break: the code of the user fails until it is
changed.

## Changes of behaviour

The old tests run with the new code. The new tests would say nothing: the author
changed them together with the code.

- A test that fails with the old code too does not count.
- A test that fails with the new code runs a second time. When it does not end in
  the same way, it is put aside.
- When a break of the list explains the failure, the test belongs to that break.
- When the new code sends a message to an object of the test, such as a mock, and
  this object does not know the message, it is a new break of the list. A user
  could have written such an object. This break is only possible, and it names the test.
- All other failures are changes of behaviour.

A test can also test something that is not public. So a change of behaviour does
not decide the version number.
