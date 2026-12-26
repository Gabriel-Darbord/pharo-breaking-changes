# What is public

A break counts only when it breaks something that a user can count on. Pharo has
no rule for that: every object can call every method. So the tool has rules, and
your project can correct them.

## The rules

The first one that says something decides.

1. What the [settings of the project](#say-it-for-your-project) say.
2. A package with the word `Example`, `Examples`, `Demo`, `Demos` or `Help` in its
   name is internal.
3. A method is public when the tests, the examples, the comments or the
   documentation use a method of this name.
4. A method is internal
   - when its protocol has the word `private`;
   - when it is an example;
   - when only a tool of Pharo calls it: a page of the inspector, an entry of the
     world menu, a setting of the system;
   - when its name begins with `initialize`. An object calls it on itself.
5. A slot of an object or of the class side, a class variable or a pool is internal,
   unless a subclass in the project uses it. A user can see it only from a subclass or an
   extension method.
6. All the rest is public.

Test classes and manifests are not compared: nobody outside uses them. The same is true
for all classes of a package that has the word `Test` or `Tests` in its name, such as
`Counter-Tests`. A package such as `Counter-Testing` is compared: it can hold tools for
the tests of your users.

**Another project** that yours loads is public too, because its users get it with
your project. It is internal when the baseline says that only test packages need it. A project
that yours no longer loads at all is internal as well: a user who needs it can still
load it.

The report lists internal changes too, each with the reason. They never change
the version number.

## Say it for your project

Write a file `.breaking-changes.ston` in the root of your repository. Each field
can be left out.

```
{
	'baseline' : 'Counter',
	'groups' : [ 'Core', 'Tests' ],
	'public' : [ 'Counter>>#privateButUsed' ],
	'internal' : [ 'Counter-Internals', 'CtrCache', 'Counter>>#reset*' ]
}
```

A name is one of a package, a class or a method. A star stands for any text. A
package covers its classes, and a class covers its methods and variables.
`public` wins over `internal`.

The tool reads the file of the **new** version, because the old one often has none.
So this file can also hide a break. Read its changes in a review, as you read the
changelog.

## Why these rules

There were several ideas. To choose, `BrkVisibilityStudy` read the last versions
of 79 public projects in Tonel, on 24 December 2026. 35 of them are used by
another of these projects. The study looked at the methods that another project
really calls. They are public without a doubt, because somebody uses them. A good
rule calls all of them public, and hides many of the others.

The 35 projects have 101,730 methods, and others call 3,752 of them.

| Rule: a method is public when… | Methods that it calls public | Of the 3,752, it finds |
| --- | --- | --- |
| it is not in a `private` protocol | 98,269 | 3,696 |
| tests, examples, comments or documentation use it | 25,019 | 2,066 |
| another known project calls it, without counting the project that is asked | 3,206 | 862 |
| one of the first two rules says so | 98,642 | 3,716 |
| **the rules of the tool say so** | 95,080 | 3,714 |

- **What others call** is the most exact rule, and it misses most of the uses. We
  know few of the users of a project, so it cannot say that a method is not used.
- **What tests and documentation show** misses almost half of the uses.
- **Protocols** miss few uses, and hide little. In Pharo, few authors write
  `private`.
- The rules of the tool lose two uses, and hide more than three thousand methods
  more. Of the 5,369 methods with a name that begins with `initialize`, others call
  one. Of about 360 methods for tools, others call none.

A rule that misses a use hides a break. A rule that hides too little reports a
break that nobody meets. The tool prefers the second mistake, because the author
can correct it with one line in the settings.

**Slots** are different. The projects have 26,480 slots, and a subclass in another
project uses 43 of them at most. To call all slots public would report many
changes that nobody can see. With the rule *a subclass in the project uses it*,
1,139 slots are public, and these hold 13 of the used ones. The rule *the class has
a subclass in the project* finds 24, and calls four times more slots public.

The idea to look at the protocols, the tests and the examples comes from
[VisibilityDeductor](https://github.com/olekscode/VisibilityDeductor), by Oleksandr
Zaitsev. The list of projects comes from
[pharo-downstream](https://github.com/Gabriel-Darbord/pharo-downstream).
