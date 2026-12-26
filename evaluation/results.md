# Results

The script `scripts/evaluate.sh` writes this page from the pairs of versions in `pairs.json`.
The page [docs/evaluation.md](../docs/evaluation.md) says how it works and what the numbers mean.

## In short

| What | Number |
| --- | --- |
| Pairs that count | 53 |
| Projects among them | 38 |
| Pairs on Pharo 13 | 21 |
| Pairs on Pharo 14 | 17 |
| Pairs on Pharo 15 | 15 |
| Old tests that pass on the old code | 25390 |
| Old tests that fail because of a break | 161 |
| Of these, in the report | 156 |
| Of these, missed | 5 |
| Old tests that fail for another reason | 252 |
| Certain breaks run again in new images | 551 |
| Of these, not true | 0 |

## The number of the author and the advice

| The author chose | Agreed | Tool stricter | Tool looser |
| --- | --- | --- | --- |
| patch | 8 | 12 | 0 |
| minor | 9 | 8 | 4 |
| major | 9 | 0 | 3 |

## Each pair

| Versions | Pharo | Author | Advice | Certain | Possible | Internal | Old tests | Fail because of a break | Missed | Fail for another reason |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Aconcagua v11.2.0 to v11.2.1 | 13 | patch | major | 4 | 0 | 3 | 161 | 11 | 0 | 0 |
| Aconcagua v11.4.0 to v11.4.1 | 13 | patch | patch | 0 | 0 | 0 | 206 | 0 | 0 | 0 |
| Aconcagua v11.4.1 to v11.5.0 | 13 | minor | minor | 0 | 0 | 0 | 211 | 0 | 0 | 0 |
| Bell v4.1.0 to v4.2.0 | 13 | minor | minor | 0 | 0 | 0 | 35 | 0 | 0 | 0 |
| Boardwalk v7.1.0 to v8.0.0 | 13 | major | major | 1 | 0 | 0 | 78 | 0 | 0 | 0 |
| Buoy v7.1.0 to v8.0.0 | 13 | major | minor | 0 | 1 | 0 | 484 | 0 | 0 | 0 |
| Buoy v8.1.0 to v8.2.0 | 13 | minor | minor | 0 | 3 | 1 | 533 | 0 | 0 | 0 |
| Buoy v8.2.0 to v8.3.0 | 14 | minor | minor | 0 | 0 | 0 | 539 | 0 | 0 | 0 |
| Buoy v8.3.0 to v8.4.0 | 13 | minor | minor | 0 | 1 | 0 | 540 | 0 | 0 | 0 |
| CTTrie v1.0.0 to v1.0.1 | 15 | patch | patch | 0 | 0 | 0 | 41 | 0 | 0 | 0 |
| Chalten v11.0.1 to v11.1.0 | 13 | minor | minor | 0 | 0 | 0 | 347 | 0 | 0 | 0 |
| ChatPharo v1.4.6 to v1.4.7 | 14 | patch | major | 13 | 1 | 12 | 1303 | 6 | 0 | 17 |
| Containers-Stack v1.0 to v1.0.1 | 15 | patch | major | 4 | 0 | 1 | 15 | 4 | 0 | 0 |
| FAST v3.0.0 to v3.1.0 | 14 | minor | major | 39 | 11 | 1 | 11 | 0 | 0 | 0 |
| Fame v1.1.10 to v1.2.0 | 15 | minor | major | 1 | 0 | 1 | 271 | 0 | 0 | 1 |
| Fame v1.1.9 to v1.1.10 | 14 | patch | major | 8 | 0 | 4 | 255 | 0 | 0 | 2 |
| Fame v1.2.0 to v1.2.1 | 15 | patch | patch | 0 | 0 | 1 | 272 | 0 | 0 | 0 |
| FastJava v4.2.0 to v4.3.0 | 14 | minor | major | 2 | 0 | 2 | 617 | 0 | 0 | 3 |
| Ghost v7.0.0 to v7.0.1 | 14 | patch | major | 1 | 0 | 1 | 49 | 0 | 0 | 0 |
| GitLabHealth 1.3.2 to 2.0.0 | 14 | major | major | 19 | 29 | 7 | 277 | 117 | 0 | 0 |
| Glorp v9.0.7 to v9.0.8 | 14 | patch | patch | 0 | 0 | 1 | 260 | 0 | 0 | 0 |
| Hyperspace v7.0.0 to v7.1.0 | 13 | minor | patch | 0 | 0 | 0 | 141 | 0 | 0 | 0 |
| Hyperspace v7.1.1 to v8.0.0 | 13 | major | minor | 0 | 0 | 0 | 147 | 0 | 0 | 0 |
| JRPC v3.3.0 to v4.0.0 | 13 | major | major | 1 | 2 | 1 | 81 | 0 | 0 | 1 |
| JRPC v4.0.0 to v4.0.1 | 15 | patch | minor | 0 | 0 | 0 | 91 | 0 | 0 | 0 |
| Kepler v7.0.0 to v8.0.0 | 13 | major | major | 7 | 0 | 1 | 50 | 8 | 0 | 8 |
| MCP v4.14.0 to v4.15.0 | 15 | minor | minor | 0 | 0 | 0 | 1709 | 0 | 0 | 2 |
| MCP v4.16.0 to v4.17.0 | 14 | minor | major | 1 | 0 | 9 | 1764 | 0 | 0 | 3 |
| MaterialDesignLite v2.4.2 to v2.4.3 | 14 | patch | patch | 0 | 1 | 0 | 553 | 0 | 0 | 0 |
| Matrix v1.0.2 to v1.0.3 | 13 | patch | minor | 0 | 0 | 0 | 155 | 0 | 0 | 0 |
| Microdown v2.13.0 to v2.13.1 | 15 | patch | patch | 0 | 0 | 0 | 1566 | 0 | 0 | 0 |
| Mocketry v7.0.3 to v7.0.4 | 14 | patch | patch | 0 | 0 | 0 | 316 | 0 | 0 | 0 |
| MuTalk v2.6.0 to v3.0.3 | 13 | major | minor | 0 | 0 | 4 | 343 | 0 | 0 | 0 |
| Mustache v1.3 to v1.4 | 14 | minor | major | 1 | 0 | 0 | 47 | 0 | 0 | 0 |
| OpenPonk v5.0.0 to v5.0.1 | 14 | patch | minor | 0 | 0 | 0 | 480 | 0 | 0 | 1 |
| OpenTelemetry v1.5.0 to v1.6.0 | 15 | minor | patch | 0 | 0 | 2 | 1180 | 0 | 0 | 3 |
| PCRE2 v1.0.1 to v2.0.0 | 15 | major | major | 17 | 1 | 69 | 260 | 4 | 4 | 19 |
| PCRE2 v2.0.0 to v2.1.0 | 14 | minor | major | 77 | 0 | 4 | 516 | 2 | 0 | 0 |
| PCRE2 v2.2.0 to v2.2.1 | 15 | patch | minor | 0 | 0 | 0 | 470 | 0 | 0 | 1 |
| PCRE2 v2.2.1 to v2.3.0 | 15 | minor | major | 22 | 0 | 8 | 476 | 0 | 0 | 2 |
| PharoBackwardCompatibility v1.22.0 to v1.23.0 | 15 | minor | patch | 0 | 0 | 0 | 1 | 0 | 0 | 0 |
| RenoirSt v8.1.0 to v9.0.0 | 13 | major | major | 1 | 0 | 0 | 192 | 0 | 0 | 0 |
| SmaCC v3.0.180 to v3.0.181 | 15 | patch | patch | 0 | 0 | 0 | 425 | 0 | 0 | 0 |
| Stargate v11.1.2 to v12.0.0 | 13 | major | major | 6 | 0 | 20 | 366 | 6 | 1 | 126 |
| StateSpecs v5.0.2 to v5.0.3 | 13 | patch | major | 4 | 0 | 1 | 196 | 0 | 0 | 0 |
| Superluminal v7.1.0 to v7.2.0 | 13 | minor | patch | 0 | 0 | 0 | 96 | 0 | 0 | 1 |
| Talents v4.0.0 to v4.0.1 | 15 | patch | minor | 0 | 0 | 0 | 41 | 0 | 0 | 0 |
| TinyLogger v1.3.2 to v1.4.0 | 13 | minor | minor | 0 | 1 | 0 | 39 | 0 | 0 | 0 |
| TinyLogger v1.4.0 to v2.0.0 | 14 | major | major | 4 | 2 | 2 | 46 | 3 | 0 | 7 |
| TinyLogger v2.0.0 to v2.1.0 | 15 | minor | minor | 0 | 0 | 1 | 54 | 0 | 0 | 0 |
| Willow v15.0.0 to v16.0.0 | 13 | major | major | 1 | 1 | 0 | 543 | 0 | 0 | 55 |
| XMLParser v3.6.2 to v3.6.3 | 14 | patch | minor | 0 | 0 | 0 | 5917 | 0 | 0 | 0 |
| XPath 2.2.0 to v2.3.0 | 14 | minor | major | 14 | 2 | 11 | 624 | 0 | 0 | 0 |

## Missed breaks and proofs that do not hold

- PCRE2 v1.0.1 to v2.0.0, `LibPCRE2Test>>#testSerializeDeserializeConvenienceDecodesAllCodes`: message never understood, Message not understood: PCRE2MatcherPharoBackend >> #getHandle
- PCRE2 v1.0.1 to v2.0.0, `PCRE2SessionManagerTest>>#testShutDownWithSerialization`: message never understood, Message not understood: PCRE2MatcherPharoBackend >> #getHandle
- PCRE2 v1.0.1 to v2.0.0, `PCRE2SessionManagerTest>>#testStartUpWithMixedWidthSerialization`: message never understood, Message not understood: PCRE2MatcherPharoBackend >> #getHandle
- PCRE2 v1.0.1 to v2.0.0, `PCRE2SessionManagerTest>>#testStartUpWithSerialization`: message never understood, Message not understood: PCRE2MatcherPharoBackend >> #getHandle
- Stargate v11.1.2 to v12.0.0, `PetOrdersRESTfulControllerTest>>#testShipmentHistorySelfLink`: message never understood, receiver of "asUrl" is nil

## Breaks in quiet patch versions

The author chose a patch number and all the old tests pass, in 14 pairs. The tool still reports these public breaks there:

- Ghost v7.0.0 to v7.0.1, certain: `GHTMinimalGhost>>#inspectorIcon` is gone
- MaterialDesignLite v2.4.2 to v2.4.3, possible: `MDLMAListCompositionComponent` no longer inherits from `MAListCompositonComponent`
- StateSpecs v5.0.2 to v5.0.3, certain: `SpecOfEquality>>#gtInspectorIn:forFailedValidationOf:` is gone
- StateSpecs v5.0.2 to v5.0.3, certain: `SpecOfObjectState>>#gtInspectorIn:forFailedValidationOf:` is gone
- StateSpecs v5.0.2 to v5.0.3, certain: `SpecOfString>>#gtInspectorIn:forFailedValidationOf:` is gone
- StateSpecs v5.0.2 to v5.0.3, certain: The baseline no longer has the package `StateSpecs-GTTools`

## Pairs that do not count

- Buoy v8.4.0 to v8.5.0 on Pharo 14: The version v8.4.0 does not load in this Pharo: SubscriptOutOfBounds: 1 in #()
- CodeParadise v1.2.0 to v2.0.0 on Pharo 15: The version v1.2.0 does not load in this Pharo: MetacelloNameNotDefinedError: project group, or package named: 'CpClientEnvironment' not found when used in requires: or includes: field of package: 'CodeParadise-RemoteEnvironment' of BaselineOfCode...
- FAST v2.1.3 to v2.1.4 on Pharo 13: The version v2.1.3 does not load in this Pharo: UndeclaredVariableRead: Attempt to read undeclared variable RPackageOrganizer
- FamixTagging v1.3.7 to v1.3.8 on Pharo 14: No old test passes with the old code
- FastJava v4.6.0 to v5.0.0 on Pharo 15: No old test passes with the old code
- Mustache v1.2 to v1.3 on Pharo 13: The version v1.2 does not load in this Pharo: Instance of MetacelloProject did not understand #versionString
- PolyMath v1.0.4 to v1.0.5 on Pharo 14: The version v1.0.4 does not load in this Pharo: Error: Conflicting repositories!
- TaskIt v1.1.1 to v1.2.0 on Pharo 13: No old test passes with the old code
- Teapot v2.6.0 to v2.7.0 on Pharo 13: The version v2.7.0 does not load in this Pharo: Error: Name not found: Teapot-Tests
