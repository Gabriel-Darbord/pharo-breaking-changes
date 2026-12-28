# Which projects are ready for the new version selection?

This is the answer of `breaking-changes ready --catalog https://guillep.github.io/pharo-catalog/catalog.json`, of 2026-12-28,
with `Pharo-15.0.0+SNAPSHOT.build.361.sha.973ac431d81b6e5fdcd6a1a46175eabe4e320580 (64 Bit)`. It checks the newest version of each project, unless the list names another one.

| Answer | Projects |
| --- | --- |
| ready: it resolves as it is | 115 |
| it resolves once the repairs are made | 27 |
| a person must decide about a repair | 8 |
| the check could not be done | 7 |
| it has no version | 193 |

## The repairs

One new version of a repository can bring all that its part says. The first ones help the
most projects. A repair *to decide* was not tried: a person must choose it.

### pharo-contributions/OrderPreservingDictionary v1.6.2

[pharo-contributions/OrderPreservingDictionary](https://github.com/pharo-contributions/OrderPreservingDictionary) stops 8 projects: pharo-ai/ai, pharo-contributions/Athens-SVG, pharo-contributions/XML-Pastell, pharo-contributions/XML-XMLParser, pharo-contributions/XML-XMLParserHTML, pharo-contributions/XML-XMLParserStAX, pharo-contributions/XML-XMLWriter, pharo-contributions/XML-XPath. This is enough for pharo-contributions/XML-XMLParser, pharo-contributions/XML-XMLWriter, pharo-contributions/XML-XPath.

- Publish `v1.6.3` with the group `Tools`, as `v1.6.1` has it.
  - [pharo-contributions/OrderPreservingDictionary v1.6.1, line 24](https://github.com/pharo-contributions/OrderPreservingDictionary/blob/v1.6.1/src/BaselineOfOrderPreservingDictionary/BaselineOfOrderPreservingDictionary.class.st#L24) declared the group: `group: 'Tools' with: #();`
  - [pharo-contributions/OrderPreservingDictionary v1.6.1, line 39](https://github.com/pharo-contributions/OrderPreservingDictionary/blob/v1.6.1/src/BaselineOfOrderPreservingDictionary/BaselineOfOrderPreservingDictionary.class.st#L39) declared the group: `spec group: 'Tools' with: #('Collections-OrderPreservingDictionary-GTExtensions') ]`
  - [pharo-contributions/XML-XMLWriter 2.9.0, line 56](https://github.com/pharo-contributions/XML-XMLWriter/blob/2.9.0/src/BaselineOfXMLWriter/BaselineOfXMLWriter.class.st#L56) asks for it: `project: 'OrderPreservingDictionary Tools' copyFrom: 'OrderPreservingDictionary' with: [ spec loads: #('Tools') ]`
  - [pharo-contributions/XML-XMLWriter v3.1.3, line 53](https://github.com/pharo-contributions/XML-XMLWriter/blob/v3.1.3/src/BaselineOfXMLWriter/BaselineOfXMLWriter.class.st#L53) asks for it: `project: 'OrderPreservingDictionary Tools' with: [ spec loads: #('Tools'); className: 'BaselineOfOrderPreservingDictionary'; repository: 'github://pharo-contributions/OrderPreservingDictionary:v1.6.2' ]`
  - `v1.6.2` of OrderPreservingDictionary removed the group `Tools`, which `v1.6.1` has. A version that removes a group must have a new first number: until then, the resolver gives it to all who ask for `v1`.

### pharo-contributions/XML-XMLParserHTML 1.6.0

[pharo-contributions/XML-XMLParserHTML](https://github.com/pharo-contributions/XML-XMLParserHTML) stops 3 projects: pharo-contributions/XML-XMLParserHTML, pillar-markup/Microdown, pillar-markup/pillar.

- Publish a new version from the branch `master`, which already has the repair.
  - [pharo-contributions/XML-XMLParserHTML 1.6.0, line 43](https://github.com/pharo-contributions/XML-XMLParserHTML/blob/1.6.0/src/BaselineOfXMLParserHTML/BaselineOfXMLParserHTML.class.st#L43) asks for it: `repository: 'github://pharo-contributions/XML-XMLParser:3.5.x/src' ].`

### pharo-ai/external-dependencies, which has no version

[pharo-ai/external-dependencies](https://github.com/pharo-ai/external-dependencies) stops 2 projects: pharo-ai/ai, pharo-ai/metrics.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-ai/data-inspector master, line 19](https://github.com/pharo-ai/data-inspector/blob/master/src/BaselineOfAIDataFrameInspector/BaselineOfAIDataFrameInspector.class.st#L19) asks for it: `with: [ spec repository: 'github://pharo-ai/external-dependencies' ].`
  - [pharo-ai/datasets master, line 22](https://github.com/pharo-ai/datasets/blob/master/src/BaselineOfAIDatasets/BaselineOfAIDatasets.class.st#L22) asks for it: `baseline: 'AIExternalDataFrame' with: [ spec repository: 'github://pharo-ai/external-dependencies' ].`
  - [pharo-ai/edit-distances main, line 18](https://github.com/pharo-ai/edit-distances/blob/main/src/BaselineOfAIEditDistances/BaselineOfAIEditDistances.class.st#L18) asks for it: `with: [ spec repository: 'github://pharo-ai/external-dependencies' ].`
  - [pharo-ai/linear-models master, line 21](https://github.com/pharo-ai/linear-models/blob/master/src/BaselineOfAILinearModels/BaselineOfAILinearModels.class.st#L21) asks for it: `with: [ spec repository: 'github://pharo-ai/external-dependencies' ].`
  - [pharo-ai/metrics master, line 17](https://github.com/pharo-ai/metrics/blob/master/src/BaselineOfAIMetrics/BaselineOfAIMetrics.class.st#L17) asks for it: `baseline: 'AIExternalVectorMatrix' with: [ spec repository: 'github://pharo-ai/external-dependencies' ].`
- Write `github://PolyMathOrg/DataFrame:v2.0/src` instead of `github://PolyMathOrg/DataFrame/src`.
  - [pharo-ai/external-dependencies master, line 16](https://github.com/pharo-ai/external-dependencies/blob/master/src/BaselineOfAIExternalDataFrame/BaselineOfAIExternalDataFrame.class.st#L16) asks for it: `spec baseline: 'DataFrame' with: [ spec repository: 'github://PolyMathOrg/DataFrame/src' ].`
- Write `github://PolyMathOrg/PolyMath:v1.0.5` instead of `github://PolyMathOrg/PolyMath:master`.
  - [pharo-ai/external-dependencies master, line 16](https://github.com/pharo-ai/external-dependencies/blob/master/src/BaselineOfAIExternalPolyMath/BaselineOfAIExternalPolyMath.class.st#L16) asks for it: `spec baseline: 'PolyMath' with: [ spec repository: 'github://PolyMathOrg/PolyMath:master' ].`
- Write `github://PolyMathOrg/vector-matrix:v1.0.3` instead of `github://PolyMathOrg/vector-matrix:master`.
  - [pharo-ai/external-dependencies master, line 15](https://github.com/pharo-ai/external-dependencies/blob/master/src/BaselineOfAIExternalVectorMatrix/BaselineOfAIExternalVectorMatrix.class.st#L15) asks for it: `spec baseline: 'MathVectorMatrix' with: [ spec repository: 'github://PolyMathOrg/vector-matrix:master' ].`

### pharo-ai/metrics v1.0.0

[pharo-ai/metrics](https://github.com/pharo-ai/metrics) stops 2 projects: pharo-ai/ai, pharo-ai/metrics.

- Publish a new version from the branch `master`, which already has the repair.
  - [pharo-ai/metrics v1.0.0, line 20](https://github.com/pharo-ai/metrics/blob/v1.0.0/src/BaselineOfAIMetrics/BaselineOfAIMetrics.class.st#L20) asks for it: `repository: 'github://PolyMathOrg/PolyMath:master/src';`
- Write `github://pharo-ai/external-dependencies:v1.0.0` instead of `github://pharo-ai/external-dependencies`.
  - [pharo-ai/metrics master, line 17](https://github.com/pharo-ai/metrics/blob/master/src/BaselineOfAIMetrics/BaselineOfAIMetrics.class.st#L17) asks for it: `baseline: 'AIExternalVectorMatrix' with: [ spec repository: 'github://pharo-ai/external-dependencies' ].`

### pillar-markup/Microdown v2.13.1

[pillar-markup/Microdown](https://github.com/pillar-markup/Microdown) stops 2 projects: pillar-markup/Microdown, pillar-markup/pillar.

- Write `github://pharo-contributions/XML-XMLParserHTML:1.6.0` instead of `github://pharo-contributions/XML-XMLParserHTML`.
  - [pillar-markup/Microdown v2.13.1, line 23](https://github.com/pillar-markup/Microdown/blob/v2.13.1/src/BaselineOfMicrodown/BaselineOfMicrodown.class.st#L23) asks for it: `repository: 'github://pharo-contributions/XML-XMLParserHTML' ].`

### pharo-ai/a-priori v1.0.0

[pharo-ai/a-priori](https://github.com/pharo-ai/a-priori) stops 1 project: pharo-ai/a-priori. This is enough for it.

- Publish a new version from the branch `master`, which already has the repair.
  - [pharo-ai/a-priori v1.0.0, line 14](https://github.com/pharo-ai/a-priori/blob/v1.0.0/src/BaselineOfAIAPriori/BaselineOfAIAPriori.class.st#L14) asks for it: `with: [ spec repository: 'github://olekscode/Containers-OrderedSet/src' ].`
- Write `github://pharo-containers/Containers-OrderedSet:v1.0.0/src` instead of `github://pharo-containers/Containers-OrderedSet/src`.
  - [pharo-ai/a-priori master, line 14](https://github.com/pharo-ai/a-priori/blob/master/src/BaselineOfAIAPriori/BaselineOfAIAPriori.class.st#L14) asks for it: `with: [ spec repository: 'github://pharo-containers/Containers-OrderedSet/src' ].`

### pharo-contributions/Artefact v1.0.3

[pharo-contributions/Artefact](https://github.com/pharo-contributions/Artefact) stops 1 project: pharo-contributions/Artefact. This is enough for it.

- Write `github://zweidenker/Units:1.0/src` instead of `github://zweidenker/Units/src`.
  - [pharo-contributions/Artefact v1.0.3, line 82](https://github.com/pharo-contributions/Artefact/blob/v1.0.3/src/BaselineOfArtefact/BaselineOfArtefact.class.st#L82) asks for it: `spec baseline: 'Units' with: [ spec repository: 'github://zweidenker/Units/src' ]`

### pharo-contributions/TheNoteTaker v1.0.0

[pharo-contributions/TheNoteTaker](https://github.com/pharo-contributions/TheNoteTaker) stops 1 project: pharo-contributions/TheNoteTaker. This is enough for it.

- Write `github://pillar-markup/Microdown:v2.13.1/src` instead of `github://pillar-markup/Microdown:dev/src`.
  - [pharo-contributions/TheNoteTaker v1.0.0, line 55](https://github.com/pharo-contributions/TheNoteTaker/blob/v1.0.0/src/BaselineOfTheNoteTaker/BaselineOfTheNoteTaker.class.st#L55) asks for it: `repository: 'github://pillar-markup/Microdown:dev/src';`

### pharo-graphics/RoassalExporters v1.02

[pharo-graphics/RoassalExporters](https://github.com/pharo-graphics/RoassalExporters) stops 1 project: pharo-graphics/RoassalExporters. This is enough for it.

- Write `github://zweidenker/Units:1.0` instead of `github://zweidenker/Units`.
  - [pharo-graphics/RoassalExporters v1.02, line 30](https://github.com/pharo-graphics/RoassalExporters/blob/v1.02/src/BaselineOfRoassalExporters/BaselineOfRoassalExporters.class.st#L30) asks for it: `with: [ spec repository: 'github://zweidenker/Units' ].`

### pharo-ide/Seamless v4.0.0

[pharo-ide/Seamless](https://github.com/pharo-ide/Seamless) stops 1 project: pharo-ide/Seamless. This is enough for it.

- Write `github://pharo-ide/Ghost:v7.0.1` instead of `github://pharo-ide/Ghost:v6.0.2`.
  - [pharo-ide/Seamless v4.0.0, line 29](https://github.com/pharo-ide/Seamless/blob/v4.0.0/BaselineOfSeamless/BaselineOfSeamless.class.st#L29) asks for it: `repository: 'github://pharo-ide/Ghost:v6.0.2';`

### pharo-nosql/OmniBase v1.6

[pharo-nosql/OmniBase](https://github.com/pharo-nosql/OmniBase) stops 1 project: pharo-nosql/OmniBase. This is enough for it.

- Publish a new version from the branch `master`, which already has the repair.
  - [pharo-nosql/OmniBase v1.6, line 14](https://github.com/pharo-nosql/OmniBase/blob/v1.6/src/BaselineOfOmniBase/BaselineOfOmniBase.class.st#L14) asks for it: `spec package: 'OmniBase' with: [ spec requires: #('OSProcess')].`
  - [pharo-nosql/OmniBase v1.6, line 23](https://github.com/pharo-nosql/OmniBase/blob/v1.6/src/BaselineOfOmniBase/BaselineOfOmniBase.class.st#L23) asks for it: `spec configuration: 'OSProcess' with: [`

### pharo-project/pharo-launcher 3.4.5

[pharo-project/pharo-launcher](https://github.com/pharo-project/pharo-launcher) stops 1 project: pharo-project/pharo-launcher. This is enough for it.

- Write `github://pharo-contributions/OSSubprocess:v2.0.1/repository` instead of `github://pharo-contributions/OSSubprocess:master/repository`.
  - [pharo-project/pharo-launcher 3.4.5, line 85](https://github.com/pharo-project/pharo-launcher/blob/3.4.5/src/BaselineOfPharoLauncher/BaselineOfPharoLauncher.class.st#L85) asks for it: `with: [ spec repository: 'github://pharo-contributions/OSSubprocess:master/repository' ]`
- Write `github://pharo-contributions/XML-XMLParser:v3.6.3` instead of `github://pharo-contributions/XML-XMLParser:3.5.x`.
  - [pharo-project/pharo-launcher 3.4.5, line 110](https://github.com/pharo-project/pharo-launcher/blob/3.4.5/src/BaselineOfPharoLauncher/BaselineOfPharoLauncher.class.st#L110) asks for it: `repository: 'github://pharo-contributions/XML-XMLParser:3.5.x';`
- Write `github://pharo-contributions/clap-st:0.1/src` instead of `github://pharo-contributions/clap-st:master/src`.
  - [pharo-project/pharo-launcher 3.4.5, line 69](https://github.com/pharo-project/pharo-launcher/blob/3.4.5/src/BaselineOfPharoLauncher/BaselineOfPharoLauncher.class.st#L69) asks for it: `with: [ spec repository: 'github://pharo-contributions/clap-st:master/src' ]`
- Write `github://svenvc/ston:v10.0/repository` instead of `github://svenvc/ston:master/repository`.
  - [pharo-project/pharo-launcher 3.4.5, line 101](https://github.com/pharo-project/pharo-launcher/blob/3.4.5/src/BaselineOfPharoLauncher/BaselineOfPharoLauncher.class.st#L101) asks for it: `with: [ spec repository: 'github://svenvc/ston:master/repository' ]`

### pharo-rdbms/Pharo-MySQL v1.0

[pharo-rdbms/Pharo-MySQL](https://github.com/pharo-rdbms/Pharo-MySQL) stops 1 project: pharo-rdbms/Pharo-MySQL. This is enough for it.

- Write `github://svenvc/NeoJSON:v18/repository` instead of `github://svenvc/NeoJSON:master/repository`.
  - [pharo-rdbms/Pharo-MySQL v1.0, line 21](https://github.com/pharo-rdbms/Pharo-MySQL/blob/v1.0/BaselineOfMySQL/BaselineOfMySQL.class.st#L21) asks for it: `baseline: 'NeoJSON' with: [ spec repository: 'github://svenvc/NeoJSON:master/repository' ];`
- Write `github://svenvc/ztimestamp:v26/repository` instead of `github://svenvc/ztimestamp:master/repository`.
  - [pharo-rdbms/Pharo-MySQL v1.0, line 22](https://github.com/pharo-rdbms/Pharo-MySQL/blob/v1.0/BaselineOfMySQL/BaselineOfMySQL.class.st#L22) asks for it: `baseline: 'ZTimestamp' with: [ spec repository: 'github://svenvc/ztimestamp:master/repository' ];`

### pharo-spec/ColorPicker v1.0.0

[pharo-spec/ColorPicker](https://github.com/pharo-spec/ColorPicker) stops 1 project: pharo-spec/ColorPicker. This is enough for it.

- Write `github://pharo-graphics/Roassal:v1.7.7/src` instead of `github://pharo-graphics/Roassal:Pharo15/src`.
  - [pharo-spec/ColorPicker v1.0.0, line 29](https://github.com/pharo-spec/ColorPicker/blob/v1.0.0/src/BaselineOfColorPicker/BaselineOfColorPicker.class.st#L29) asks for it: `baseline: 'Roassal'`

### pharo-spec/NewTools v0.11.1

[pharo-spec/NewTools](https://github.com/pharo-spec/NewTools) stops 1 project: pharo-spec/NewTools. This is enough for it.

- Write `github://pharo-spec/ScriptableDebugger:v1.0.2/src` instead of `github://pharo-spec/ScriptableDebugger:Pharo15/src`.
  - [pharo-spec/NewTools v0.11.1, line 380](https://github.com/pharo-spec/NewTools/blob/v0.11.1/src/BaselineOfNewTools/BaselineOfNewTools.class.st#L380) asks for it: `spec baseline: 'Sindarin' with: [`

### pharo-spec/NewTools-WelcomeBrowser v1.1.0

[pharo-spec/NewTools-WelcomeBrowser](https://github.com/pharo-spec/NewTools-WelcomeBrowser) stops 1 project: pharo-spec/NewTools-WelcomeBrowser. This is enough for it.

- Write `github://pillar-markup/Microdown:v2.13.1/src` instead of `github://pillar-markup/Microdown:Pharo15/src`.
  - [pharo-spec/NewTools-WelcomeBrowser v1.1.0, line 33](https://github.com/pharo-spec/NewTools-WelcomeBrowser/blob/v1.1.0/src/BaselineOfWelcomeBrowser/BaselineOfWelcomeBrowser.class.st#L33) asks for it: `spec baseline: 'Microdown' with: [`

### estebanlm/MCP, which has no version

[estebanlm/MCP](https://github.com/estebanlm/MCP) stops 1 project: pharo-pulsar/pulsar.

- Publish a first version, such as `v1.0.0`, from the branch `main`. A baseline can name only a version.
  - [pharo-pulsar/pulsar v0.1.6, line 67](https://github.com/pharo-pulsar/pulsar/blob/v0.1.6/src/BaselineOfPulsar/BaselineOfPulsar.class.st#L67) asks for it: `repository: 'github://estebanlm/MCP:main/src';`
- Write `github://Evref-BL/PharoCompatibility:v1.0.0/src` instead of `github://Evref-BL/PharoCompatibility:main/src`.
  - [estebanlm/MCP main, line 22](https://github.com/estebanlm/MCP/blob/main/src/BaselineOfMCP/BaselineOfMCP.class.st#L22) asks for it: `spec repository: 'github://Evref-BL/PharoCompatibility:main/src' ];`

### estebanlm/Spec-LibAdwaita, which has no version

[estebanlm/Spec-LibAdwaita](https://github.com/estebanlm/Spec-LibAdwaita) stops 1 project: pharo-pulsar/pulsar.

- Publish a first version, such as `v1.0.0`, from the branch `main`. A baseline can name only a version.
  - [pharo-pulsar/pulsar v0.1.6, line 12](https://github.com/pharo-pulsar/pulsar/blob/v0.1.6/src/BaselineOfPulsar/BaselineOfPulsar.class.st#L12) asks for it: `spec repository: 'github://estebanlm/Spec-LibAdwaita:main' ]`
- Write `github://pharo-spec/Spec-Gtk:v1.0.0` instead of `github://pharo-spec/Spec-Gtk`.
  - [estebanlm/Spec-LibAdwaita main, line 24](https://github.com/estebanlm/Spec-LibAdwaita/blob/main/src/BaselineOfAdwaita/BaselineOfAdwaita.class.st#L24) asks for it: `with: [ spec repository: 'github://pharo-spec/Spec-Gtk' ]`

### estebanlm/Spec-VTE v0.2

[estebanlm/Spec-VTE](https://github.com/estebanlm/Spec-VTE) stops 1 project: pharo-pulsar/pulsar.

- Write `github://pharo-spec/Spec:v2.0.7` instead of `github://pharo-spec/Spec`.
  - [estebanlm/Spec-VTE v0.2, line 35](https://github.com/estebanlm/Spec-VTE/blob/v0.2/src/BaselineOfVte/BaselineOfVte.class.st#L35) asks for it: `repository: 'github://pharo-spec/Spec';`
- Write `github://pharo-spec/gtk-bindings:v1.0.0` instead of `github://pharo-spec/gtk-bindings`.
  - [estebanlm/Spec-VTE v0.2, line 25](https://github.com/estebanlm/Spec-VTE/blob/v0.2/src/BaselineOfVte/BaselineOfVte.class.st#L25) asks for it: `repository: 'github://pharo-spec/gtk-bindings';`

### Evref-BL/PharoCompatibility, which has no version

[Evref-BL/PharoCompatibility](https://github.com/Evref-BL/PharoCompatibility) stops 1 project: pharo-pulsar/pulsar.

- Publish a first version, such as `v1.0.0`, from the branch `main`. A baseline can name only a version.
  - [estebanlm/MCP main, line 22](https://github.com/estebanlm/MCP/blob/main/src/BaselineOfMCP/BaselineOfMCP.class.st#L22) asks for it: `spec repository: 'github://Evref-BL/PharoCompatibility:main/src' ];`

### evref-inria/pharo-opal-simd-bytecode, which has no version

[evref-inria/pharo-opal-simd-bytecode](https://github.com/evref-inria/pharo-opal-simd-bytecode) stops 1 project: pharo-project/pharo-vm.

- Publish a first version, such as `v1.0.0`, from the branch `main`. A baseline can name only a version.
  - [pharo-project/pharo-vm v12.0.0, line 37](https://github.com/pharo-project/pharo-vm/blob/v12.0.0/smalltalksrc/BaselineOfVMMaker/BaselineOfVMMaker.class.st#L37) asks for it: `spec repository: 'github://evref-inria/pharo-opal-simd-bytecode:main' ].`

### guillep/pharo-llvmDisassembler, which has no version

[guillep/pharo-llvmDisassembler](https://github.com/guillep/pharo-llvmDisassembler) stops 1 project: pharo-project/PharoBootstrap.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-project/pharo-vm v9.0.22, line 28](https://github.com/pharo-project/pharo-vm/blob/v9.0.22/smalltalksrc/BaselineOfVMMaker/BaselineOfVMMaker.class.st#L28) asks for it: `spec repository: 'github://guillep/pharo-llvmDisassembler' ].`
  - `v12.0.0` of VMMaker does not have this fault any more.

### guillep/pharo-unicorn, which has no version

[guillep/pharo-unicorn](https://github.com/guillep/pharo-unicorn) stops 1 project: pharo-project/PharoBootstrap.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-project/pharo-vm v9.0.22, line 26](https://github.com/pharo-project/pharo-vm/blob/v9.0.22/smalltalksrc/BaselineOfVMMaker/BaselineOfVMMaker.class.st#L26) asks for it: `spec repository: 'github://guillep/pharo-unicorn' ].`
  - `v12.0.0` of VMMaker does not have this fault any more.

### guillep/SmaCC, which has no version

[guillep/SmaCC](https://github.com/guillep/SmaCC) stops 1 project: pharo-project/pharo-vm.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-project/pharo-vm v12.0.0, line 31](https://github.com/pharo-project/pharo-vm/blob/v12.0.0/smalltalksrc/BaselineOfVMMaker/BaselineOfVMMaker.class.st#L31) asks for it: `repository: 'github://guillep/SmaCC' ].`

### pharo-ai/ai v0.8.0

[pharo-ai/ai](https://github.com/pharo-ai/ai) stops 1 project: pharo-ai/ai.

- Publish a new version from the branch `master`, which already has the repair.
  - [pharo-ai/ai v0.8.0, line 46](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L46) asks for it: `baseline: 'AIRandomPartitioner' with: [ spec repository: 'github://pharo-ai/random-partitioner/src' ];`
- Write `github://pharo-ai/APriori:v1.0.0/src` instead of `github://pharo-ai/APriori/src`.
  - [pharo-ai/ai v0.8.0, line 41](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L41) asks for it: `baseline: 'AIAPriori' with: [ spec repository: 'github://pharo-ai/APriori/src' ];`
- Write `github://pharo-ai/NgramModel:v1.0.0/src` instead of `github://pharo-ai/NgramModel/src`.
  - [pharo-ai/ai master, line 32](https://github.com/pharo-ai/ai/blob/master/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L32) asks for it: `baseline: 'AINgramModel' with: [ spec repository: 'github://pharo-ai/NgramModel/src' ] ]`
- Write `github://pharo-ai/data-imputers:v1.0.1/src` instead of `github://pharo-ai/data-imputers/src`.
  - [pharo-ai/ai master, line 25](https://github.com/pharo-ai/ai/blob/master/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L25) asks for it: `baseline: 'AIDataImputers' with: [ spec repository: 'github://pharo-ai/data-imputers/src' ];`
- Write `github://pharo-ai/data-inspector:v1.0.0/src` instead of `github://pharo-ai/data-inspector/src`.
  - [pharo-ai/ai v0.8.0, line 37](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L37) asks for it: `baseline: 'AIDataFrameInspector' with: [ spec repository: 'github://pharo-ai/data-inspector/src' ];`
- Write `github://pharo-ai/data-partitioners:v1.1.0/src` instead of `github://pharo-ai/data-partitioners/src`.
  - [pharo-ai/ai master, line 24](https://github.com/pharo-ai/ai/blob/master/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L24) asks for it: `baseline: 'AIDataPartitioners' with: [ spec repository: 'github://pharo-ai/data-partitioners/src' ];`
- Write `github://pharo-ai/data-preprocessing:v1.0.0/src` instead of `github://pharo-ai/data-preprocessing/src`.
  - [pharo-ai/ai master, line 26](https://github.com/pharo-ai/ai/blob/master/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L26) asks for it: `baseline: 'AIDataPreProcessing' with: [ spec repository: 'github://pharo-ai/data-preprocessing/src' ];`
- Write `github://pharo-ai/datasets:v1.0.0/` instead of `github://pharo-ai/datasets/`.
  - [pharo-ai/ai v0.8.0, line 47](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L47) asks for it: `baseline: 'AIDatasets' with: [ spec repository: 'github://pharo-ai/datasets/' ];`
- Write `github://pharo-ai/decision-tree-model:v1.0.0/src` instead of `github://pharo-ai/decision-tree-model/src`.
  - [pharo-ai/ai v0.8.0, line 44](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L44) asks for it: `baseline: 'DecisionTreeModel' with: [ spec repository: 'github://pharo-ai/decision-tree-model/src' ];`
- Write `github://pharo-ai/edit-distances:v1.0.0/src` instead of `github://pharo-ai/edit-distances/src`.
  - [pharo-ai/ai v0.8.0, line 49](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L49) asks for it: `baseline: 'AIEditDistances' with: [ spec repository: 'github://pharo-ai/edit-distances/src' ];`
- Write `github://pharo-ai/graph-algorithms:v1.2.10` instead of `github://pharo-ai/graph-algorithms`.
  - [pharo-ai/ai v0.8.0, line 50](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L50) asks for it: `baseline: 'AIGraphAlgorithms' with: [ spec repository: 'github://pharo-ai/graph-algorithms' ];`
- Write `github://pharo-ai/k-means:v1.0.0/src` instead of `github://pharo-ai/k-means/src`.
  - [pharo-ai/ai v0.8.0, line 39](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L39) asks for it: `baseline: 'AIKMeans' with: [ spec repository: 'github://pharo-ai/k-means/src' ];`
- Write `github://pharo-ai/k-nearest-neighbors:v1.0.0/src` instead of `github://pharo-ai/k-nearest-neighbors/src`.
  - [pharo-ai/ai v0.8.0, line 38](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L38) asks for it: `baseline: 'AIKNearestNeighbors' with: [ spec repository: 'github://pharo-ai/k-nearest-neighbors/src' ];`
- Write `github://pharo-ai/linear-models:v1.0.0/src` instead of `github://pharo-ai/linear-models/src`.
  - [pharo-ai/ai v0.8.0, line 51](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L51) asks for it: `baseline: 'AILinearModels' with: [ spec repository: 'github://pharo-ai/linear-models/src' ]`
- Write `github://pharo-ai/metrics:v1.0.0/src` instead of `github://pharo-ai/metrics/src`.
  - [pharo-ai/ai v0.8.0, line 40](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L40) asks for it: `baseline: 'AIMetrics' with: [ spec repository: 'github://pharo-ai/metrics/src' ];`
- Write `github://pharo-ai/naive-bayes-classifier:v1.0.0/src` instead of `github://pharo-ai/naive-bayes-classifier/src`.
  - [pharo-ai/ai v0.8.0, line 48](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L48) asks for it: `baseline: 'AINaiveBayesClassifier' with: [ spec repository: 'github://pharo-ai/naive-bayes-classifier/src' ];`
- Write `github://pharo-ai/nlp:v1.0.0/src` instead of `github://pharo-ai/nlp/src`.
  - [pharo-ai/ai v0.8.0, line 42](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L42) asks for it: `baseline: 'AINLP' with: [ spec repository: 'github://pharo-ai/nlp/src' ];`
- Write `github://pharo-ai/tf-idf:v1.0.0/src` instead of `github://pharo-ai/tf-idf/src`.
  - [pharo-ai/ai v0.8.0, line 45](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L45) asks for it: `baseline: 'AITfIdf' with: [ spec repository: 'github://pharo-ai/tf-idf/src' ];`

### pharo-ai/APriori v1.0.0

[pharo-ai/APriori](https://github.com/pharo-ai/APriori) stops 1 project: pharo-ai/ai.

- Publish a new version from the branch `master`, which already has the repair.
  - [pharo-ai/APriori v1.0.0, line 14](https://github.com/pharo-ai/APriori/blob/v1.0.0/src/BaselineOfAIAPriori/BaselineOfAIAPriori.class.st#L14) asks for it: `with: [ spec repository: 'github://olekscode/Containers-OrderedSet/src' ].`
- Write `github://pharo-containers/Containers-OrderedSet:v1.0.0/src` instead of `github://pharo-containers/Containers-OrderedSet/src`.
  - [pharo-ai/APriori master, line 14](https://github.com/pharo-ai/APriori/blob/master/src/BaselineOfAIAPriori/BaselineOfAIAPriori.class.st#L14) asks for it: `with: [ spec repository: 'github://pharo-containers/Containers-OrderedSet/src' ].`

### pharo-ai/data-inspector, which has no version

[pharo-ai/data-inspector](https://github.com/pharo-ai/data-inspector) stops 1 project: pharo-ai/ai.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-ai/ai v0.8.0, line 37](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L37) asks for it: `baseline: 'AIDataFrameInspector' with: [ spec repository: 'github://pharo-ai/data-inspector/src' ];`
- Write `github://pharo-ai/external-dependencies:v1.0.0` instead of `github://pharo-ai/external-dependencies`.
  - [pharo-ai/data-inspector master, line 19](https://github.com/pharo-ai/data-inspector/blob/master/src/BaselineOfAIDataFrameInspector/BaselineOfAIDataFrameInspector.class.st#L19) asks for it: `with: [ spec repository: 'github://pharo-ai/external-dependencies' ].`
- Write `github://pharo-ai/metrics:v1.0.0` instead of `github://pharo-ai/metrics`.
  - [pharo-ai/data-inspector master, line 24](https://github.com/pharo-ai/data-inspector/blob/master/src/BaselineOfAIDataFrameInspector/BaselineOfAIDataFrameInspector.class.st#L24) asks for it: `with: [ spec repository: 'github://pharo-ai/metrics' ].`

### pharo-ai/datasets, which has no version

[pharo-ai/datasets](https://github.com/pharo-ai/datasets) stops 1 project: pharo-ai/ai.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-ai/ai v0.8.0, line 47](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L47) asks for it: `baseline: 'AIDatasets' with: [ spec repository: 'github://pharo-ai/datasets/' ];`
- Write `github://pharo-ai/external-dependencies:v1.0.0` instead of `github://pharo-ai/external-dependencies`.
  - [pharo-ai/datasets master, line 22](https://github.com/pharo-ai/datasets/blob/master/src/BaselineOfAIDatasets/BaselineOfAIDatasets.class.st#L22) asks for it: `baseline: 'AIExternalDataFrame' with: [ spec repository: 'github://pharo-ai/external-dependencies' ].`

### pharo-ai/decision-tree-model, which has no version

[pharo-ai/decision-tree-model](https://github.com/pharo-ai/decision-tree-model) stops 1 project: pharo-ai/ai.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-ai/ai v0.8.0, line 44](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L44) asks for it: `baseline: 'DecisionTreeModel' with: [ spec repository: 'github://pharo-ai/decision-tree-model/src' ];`

### pharo-ai/edit-distances, which has no version

[pharo-ai/edit-distances](https://github.com/pharo-ai/edit-distances) stops 1 project: pharo-ai/ai.

- Publish a first version, such as `v1.0.0`, from the branch `main`. A baseline can name only a version.
  - [pharo-ai/ai v0.8.0, line 49](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L49) asks for it: `baseline: 'AIEditDistances' with: [ spec repository: 'github://pharo-ai/edit-distances/src' ];`
- Write `github://pharo-ai/external-dependencies:v1.0.0` instead of `github://pharo-ai/external-dependencies`.
  - [pharo-ai/edit-distances main, line 18](https://github.com/pharo-ai/edit-distances/blob/main/src/BaselineOfAIEditDistances/BaselineOfAIEditDistances.class.st#L18) asks for it: `with: [ spec repository: 'github://pharo-ai/external-dependencies' ].`
- Write `github://pharo-containers/Containers-Array2D:v1.0.0/src` instead of `github://pharo-containers/Containers-Array2D/src`.
  - [pharo-ai/edit-distances main, line 21](https://github.com/pharo-ai/edit-distances/blob/main/src/BaselineOfAIEditDistances/BaselineOfAIEditDistances.class.st#L21) asks for it: `with: [ spec repository: 'github://pharo-containers/Containers-Array2D/src' ].`

### pharo-ai/k-means, which has no version

[pharo-ai/k-means](https://github.com/pharo-ai/k-means) stops 1 project: pharo-ai/ai.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-ai/ai v0.8.0, line 39](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L39) asks for it: `baseline: 'AIKMeans' with: [ spec repository: 'github://pharo-ai/k-means/src' ];`
- Write `github://pharo-ai/edit-distances:v1.0.0/src` instead of `github://pharo-ai/edit-distances/src`.
  - [pharo-ai/k-means master, line 18](https://github.com/pharo-ai/k-means/blob/master/src/BaselineOfAIKMeans/BaselineOfAIKMeans.class.st#L18) asks for it: `with: [ spec repository: 'github://pharo-ai/edit-distances/src' ].`

### pharo-ai/k-nearest-neighbors, which has no version

[pharo-ai/k-nearest-neighbors](https://github.com/pharo-ai/k-nearest-neighbors) stops 1 project: pharo-ai/ai.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-ai/ai v0.8.0, line 38](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L38) asks for it: `baseline: 'AIKNearestNeighbors' with: [ spec repository: 'github://pharo-ai/k-nearest-neighbors/src' ];`
- Write `github://pharo-ai/edit-distances:v1.0.0/src` instead of `github://pharo-ai/edit-distances/src`.
  - [pharo-ai/k-nearest-neighbors master, line 15](https://github.com/pharo-ai/k-nearest-neighbors/blob/master/src/BaselineOfAIKNearestNeighbors/BaselineOfAIKNearestNeighbors.class.st#L15) asks for it: `with: [ spec repository: 'github://pharo-ai/edit-distances/src' ].`

### pharo-ai/lapack, which has no version

[pharo-ai/lapack](https://github.com/pharo-ai/lapack) stops 1 project: pharo-ai/ai.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-ai/linear-algebra master, line 14](https://github.com/pharo-ai/linear-algebra/blob/master/src/BaselineOfAILinearAlgebra/BaselineOfAILinearAlgebra.class.st#L14) asks for it: `with: [ spec repository: 'github://pharo-ai/lapack/src' ].`

### pharo-ai/linear-algebra, which has no version

[pharo-ai/linear-algebra](https://github.com/pharo-ai/linear-algebra) stops 1 project: pharo-ai/ai.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-ai/linear-models master, line 17](https://github.com/pharo-ai/linear-models/blob/master/src/BaselineOfAILinearModels/BaselineOfAILinearModels.class.st#L17) asks for it: `with: [ spec repository: 'github://pharo-ai/linear-algebra/src' ].`
  - [pharo-ai/nlp master, line 18](https://github.com/pharo-ai/nlp/blob/master/src/BaselineOfAINLP/BaselineOfAINLP.class.st#L18) asks for it: `with: [ spec repository: 'github://pharo-ai/linear-algebra/src' ];`
- Write `github://pharo-ai/lapack:v1.0.0/src` instead of `github://pharo-ai/lapack/src`.
  - [pharo-ai/linear-algebra master, line 14](https://github.com/pharo-ai/linear-algebra/blob/master/src/BaselineOfAILinearAlgebra/BaselineOfAILinearAlgebra.class.st#L14) asks for it: `with: [ spec repository: 'github://pharo-ai/lapack/src' ].`

### pharo-ai/linear-models, which has no version

[pharo-ai/linear-models](https://github.com/pharo-ai/linear-models) stops 1 project: pharo-ai/ai.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-ai/ai v0.8.0, line 51](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L51) asks for it: `baseline: 'AILinearModels' with: [ spec repository: 'github://pharo-ai/linear-models/src' ]`
- Write `github://pharo-ai/external-dependencies:v1.0.0` instead of `github://pharo-ai/external-dependencies`.
  - [pharo-ai/linear-models master, line 21](https://github.com/pharo-ai/linear-models/blob/master/src/BaselineOfAILinearModels/BaselineOfAILinearModels.class.st#L21) asks for it: `with: [ spec repository: 'github://pharo-ai/external-dependencies' ].`
- Write `github://pharo-ai/linear-algebra:v1.0.0/src` instead of `github://pharo-ai/linear-algebra/src`.
  - [pharo-ai/linear-models master, line 17](https://github.com/pharo-ai/linear-models/blob/master/src/BaselineOfAILinearModels/BaselineOfAILinearModels.class.st#L17) asks for it: `with: [ spec repository: 'github://pharo-ai/linear-algebra/src' ].`

### pharo-ai/naive-bayes-classifier, which has no version

[pharo-ai/naive-bayes-classifier](https://github.com/pharo-ai/naive-bayes-classifier) stops 1 project: pharo-ai/ai.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-ai/ai v0.8.0, line 48](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L48) asks for it: `baseline: 'AINaiveBayesClassifier' with: [ spec repository: 'github://pharo-ai/naive-bayes-classifier/src' ];`

### pharo-ai/NgramModel, which has no version

[pharo-ai/NgramModel](https://github.com/pharo-ai/NgramModel) stops 1 project: pharo-ai/ai.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-ai/ai master, line 32](https://github.com/pharo-ai/ai/blob/master/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L32) asks for it: `baseline: 'AINgramModel' with: [ spec repository: 'github://pharo-ai/NgramModel/src' ] ]`

### pharo-ai/nlp, which has no version

[pharo-ai/nlp](https://github.com/pharo-ai/nlp) stops 1 project: pharo-ai/ai.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-ai/ai v0.8.0, line 42](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L42) asks for it: `baseline: 'AINLP' with: [ spec repository: 'github://pharo-ai/nlp/src' ];`
- Write `github://PolyMathOrg/DataFrame:v2.0/src` instead of `github://PolyMathOrg/DataFrame/src`.
  - [pharo-ai/nlp master, line 20](https://github.com/pharo-ai/nlp/blob/master/src/BaselineOfAINLP/BaselineOfAINLP.class.st#L20) asks for it: `with: [ spec repository: 'github://PolyMathOrg/DataFrame/src' ].`
- Write `github://pharo-ai/linear-algebra:v1.0.0/src` instead of `github://pharo-ai/linear-algebra/src`.
  - [pharo-ai/nlp master, line 18](https://github.com/pharo-ai/nlp/blob/master/src/BaselineOfAINLP/BaselineOfAINLP.class.st#L18) asks for it: `with: [ spec repository: 'github://pharo-ai/linear-algebra/src' ];`
- Write `github://pharo-ai/stopwords:v1.0.0/src` instead of `github://pharo-ai/stopwords/src`.
  - [pharo-ai/nlp master, line 16](https://github.com/pharo-ai/nlp/blob/master/src/BaselineOfAINLP/BaselineOfAINLP.class.st#L16) asks for it: `with: [ spec repository: 'github://pharo-ai/stopwords/src' ];`

### pharo-ai/stopwords, which has no version

[pharo-ai/stopwords](https://github.com/pharo-ai/stopwords) stops 1 project: pharo-ai/ai.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-ai/nlp master, line 16](https://github.com/pharo-ai/nlp/blob/master/src/BaselineOfAINLP/BaselineOfAINLP.class.st#L16) asks for it: `with: [ spec repository: 'github://pharo-ai/stopwords/src' ];`

### pharo-ai/tf-idf, which has no version

[pharo-ai/tf-idf](https://github.com/pharo-ai/tf-idf) stops 1 project: pharo-ai/ai.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-ai/ai v0.8.0, line 45](https://github.com/pharo-ai/ai/blob/v0.8.0/src/BaselineOfAIPharo/BaselineOfAIPharo.class.st#L45) asks for it: `baseline: 'AITfIdf' with: [ spec repository: 'github://pharo-ai/tf-idf/src' ];`

### pharo-contributions/Athens-SVG v1.0.0

[pharo-contributions/Athens-SVG](https://github.com/pharo-contributions/Athens-SVG) stops 1 project: pharo-contributions/Athens-SVG.

- Write `github://SmaCCRefactoring/SmaCC:v2.0.5` instead of `github://SmaCCRefactoring/SmaCC`.
  - [pharo-contributions/Athens-SVG v1.0.0, line 18](https://github.com/pharo-contributions/Athens-SVG/blob/v1.0.0/src/BaselineOfAthensSVG/BaselineOfAthensSVG.class.st#L18) asks for it: `spec repository: 'github://SmaCCRefactoring/SmaCC'; loads: 'Runtime' ].`
- Write `github://pharo-contributions/XML-XMLParser:v3.6.3/src` instead of `github://pharo-contributions/XML-XMLParser/src`.
  - [pharo-contributions/Athens-SVG v1.0.0, line 16](https://github.com/pharo-contributions/Athens-SVG/blob/v1.0.0/src/BaselineOfAthensSVG/BaselineOfAthensSVG.class.st#L16) asks for it: `spec repository: 'github://pharo-contributions/XML-XMLParser/src' ].`

### pharo-contributions/SimpleRene, which has no version

[pharo-contributions/SimpleRene](https://github.com/pharo-contributions/SimpleRene) stops 1 project: pharo-nosql/voyage.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-nosql/voyage v3.1, line 6](https://github.com/pharo-nosql/voyage/blob/v3.1/mc/BaselineOfVoyage.package/BaselineOfVoyage.class/instance/simpleRene..st#L6) asks for it: `repository: 'github://pharo-contributions/SimpleRene';`

### pharo-contributions/XML-Pastell 1.6.0

[pharo-contributions/XML-Pastell](https://github.com/pharo-contributions/XML-Pastell) stops 1 project: pharo-contributions/XML-Pastell.

- Write `github://pharo-contributions/XML-XMLParser:v3.6.3/src` instead of `github://pharo-contributions/XML-XMLParser:3.5.x/src`.
  - [pharo-contributions/XML-Pastell 1.6.0, line 42](https://github.com/pharo-contributions/XML-Pastell/blob/1.6.0/src/BaselineOfPastell/BaselineOfPastell.class.st#L42) asks for it: `repository: 'github://pharo-contributions/XML-XMLParser:3.5.x/src' ].`

### pharo-contributions/XML-XMLParserStAX 1.4.0

[pharo-contributions/XML-XMLParserStAX](https://github.com/pharo-contributions/XML-XMLParserStAX) stops 1 project: pharo-contributions/XML-XMLParserStAX.

- Publish a new version from the branch `master`, which already has the repair.
  - [pharo-contributions/XML-XMLParserStAX 1.4.0, line 45](https://github.com/pharo-contributions/XML-XMLParserStAX/blob/1.4.0/src/BaselineOfXMLParserStAX/BaselineOfXMLParserStAX.class.st#L45) asks for it: `repository: 'github://pharo-contributions/XML-XMLParser:3.5.x/src' ].`

### pharo-contributions/XML-XMLWriter 2.9.0

[pharo-contributions/XML-XMLWriter](https://github.com/pharo-contributions/XML-XMLWriter) stops 1 project: pharo-ai/ai.

- Write `github://pharo-contributions/OrderPreservingDictionary:v1.6.2/src` instead of `github://pharo-contributions/OrderPreservingDictionary:1.5.x/src`.
  - [pharo-contributions/XML-XMLWriter 2.9.0, line 52](https://github.com/pharo-contributions/XML-XMLWriter/blob/2.9.0/src/BaselineOfXMLWriter/BaselineOfXMLWriter.class.st#L52) asks for it: `repository: 'github://pharo-contributions/OrderPreservingDictionary:1.5.x/src' ].`
  - `v3.1.3` of XMLWriter does not have this fault any more.

### pharo-graphics/Miroplo v0.9.1

[pharo-graphics/Miroplo](https://github.com/pharo-graphics/Miroplo) stops 1 project: pharo-graphics/Miroplo.

- Write `github://pharo-graphics/Bloc:v3.2.0/src` instead of `github://pharo-graphics/Bloc:dev/src`.
  - [pharo-graphics/Miroplo v0.9.1, line 31](https://github.com/pharo-graphics/Miroplo/blob/v0.9.1/src/BaselineOfMiroplo/BaselineOfMiroplo.class.st#L31) asks for it: `baseline: 'Bloc' with: [ spec repository: 'github://pharo-graphics/Bloc:dev/src' ];`
- Write `github://pharo-graphics/Rainbows:v1.0.0/src` instead of `github://pharo-graphics/Rainbows:master/src`.
  - [pharo-graphics/Miroplo v0.9.1, line 32](https://github.com/pharo-graphics/Miroplo/blob/v0.9.1/src/BaselineOfMiroplo/BaselineOfMiroplo.class.st#L32) asks for it: `baseline: 'Rainbows' with: [ spec repository: 'github://pharo-graphics/Rainbows:master/src' ].`

### pharo-graphics/Rainbows, which has no version

[pharo-graphics/Rainbows](https://github.com/pharo-graphics/Rainbows) stops 1 project: pharo-graphics/Miroplo.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-graphics/Miroplo v0.9.1, line 32](https://github.com/pharo-graphics/Miroplo/blob/v0.9.1/src/BaselineOfMiroplo/BaselineOfMiroplo.class.st#L32) asks for it: `baseline: 'Rainbows' with: [ spec repository: 'github://pharo-graphics/Rainbows:master/src' ].`

### pharo-graphics/Spec-Toplo v0.11.0

[pharo-graphics/Spec-Toplo](https://github.com/pharo-graphics/Spec-Toplo) stops 1 project: pharo-graphics/Spec-Toplo.

- *To decide:* Repair the baseline: it does not run.
  - The resolver says: NotYetImplemented: #declareRoassalBlocPackageOn: is not yet implemented in BaselineOfSpecToplo in SpecToplo v0.11.0.
  - [pharo-graphics/Spec-Toplo v0.11.0, line 13](https://github.com/pharo-graphics/Spec-Toplo/blob/v0.11.0/src/BaselineOfSpecToplo/BaselineOfSpecToplo.class.st#L13) does not run: `self declareRoassalBlocPackageOn: spec.`
  - [pharo-graphics/Spec-Toplo v0.11.0, line 38](https://github.com/pharo-graphics/Spec-Toplo/blob/v0.11.0/src/BaselineOfSpecToplo/BaselineOfSpecToplo.class.st#L38) does not run: `BaselineOfSpecToplo >> declareRoassalBlocPackageOn: spec [`

### pharo-ide/ObjectStatistics v1.0.3

[pharo-ide/ObjectStatistics](https://github.com/pharo-ide/ObjectStatistics) stops 1 project: pharo-ide/TelePharo.

- Write `github://dionisiydk/Mocketry:v7.0.4` instead of `github://dionisiydk/Mocketry:v6.0.3`.
  - [pharo-ide/ObjectStatistics v1.0.3, line 16](https://github.com/pharo-ide/ObjectStatistics/blob/v1.0.3/BaselineOfObjectStatistics/BaselineOfObjectStatistics.class.st#L16) asks for it: `spec repository: 'github://dionisiydk/Mocketry:v6.0.3' ].`
  - `v2.0.1` of ObjectStatistics does not have this fault any more.
- Write `github://dionisiydk/StateSpecs:v5.0.4` instead of `github://dionisiydk/StateSpecs:v4.0.2`.
  - [pharo-ide/ObjectStatistics v1.0.3, line 13](https://github.com/pharo-ide/ObjectStatistics/blob/v1.0.3/BaselineOfObjectStatistics/BaselineOfObjectStatistics.class.st#L13) asks for it: `repository: 'github://dionisiydk/StateSpecs:v4.0.2';`
  - `v2.0.1` of ObjectStatistics does not have this fault any more.

### pharo-ide/Seamless v3.0.1

[pharo-ide/Seamless](https://github.com/pharo-ide/Seamless) stops 1 project: pharo-ide/TelePharo.

- Write `github://dionisiydk/Mocketry:v7.0.4` instead of `github://dionisiydk/Mocketry:v6.0.3`.
  - [pharo-ide/Seamless v3.0.1, line 49](https://github.com/pharo-ide/Seamless/blob/v3.0.1/BaselineOfSeamless/BaselineOfSeamless.class.st#L49) asks for it: `spec repository: 'github://dionisiydk/Mocketry:v6.0.3' ].`
  - `v4.0.0` of Seamless does not have this fault any more.
- Write `github://pharo-ide/Ghost:v7.0.1` instead of `github://pharo-ide/Ghost:v5.0.2`.
  - [pharo-ide/Seamless v3.0.1, line 29](https://github.com/pharo-ide/Seamless/blob/v3.0.1/BaselineOfSeamless/BaselineOfSeamless.class.st#L29) asks for it: `repository: 'github://pharo-ide/Ghost:v5.0.2';`
  - `v4.0.0` of Seamless does not have this fault any more.

### pharo-ide/TelePharo v0.5.2

[pharo-ide/TelePharo](https://github.com/pharo-ide/TelePharo) stops 1 project: pharo-ide/TelePharo.

- Publish a new version from the branch `master`, which already has the repair.
  - [pharo-ide/TelePharo v0.5.2, line 32](https://github.com/pharo-ide/TelePharo/blob/v0.5.2/BaselineOfTelePharo.package/BaselineOfTelePharo.class/instance/baseline..st#L32) asks for it: `repository: 'github://dionisiydk/StateSpecs:v4.0.2';`

### pharo-llm/chatpharo v1.6.0

[pharo-llm/chatpharo](https://github.com/pharo-llm/chatpharo) stops 1 project: pharo-llm/chatpharo.

- *To decide:* Repair the baseline: it does not run.
  - The resolver says: Undeclared variable named ChatPharoSettings in showFirstLaunchSetupIfNeeded, Undeclared variable named ChatPharoSetupPresenter in showFirstLaunchSetupIfNeeded in AIChatPharo v1.6.0.
  - [pharo-llm/chatpharo v1.6.0, line 90](https://github.com/pharo-llm/chatpharo/blob/v1.6.0/src/BaselineOfAIChatPharo/BaselineOfAIChatPharo.class.st#L90) does not run: `ChatPharoSettings default isConfigured ifFalse: [`

### pharo-llm/pharo-rag v1.0.0

[pharo-llm/pharo-rag](https://github.com/pharo-llm/pharo-rag) stops 1 project: pharo-llm/pharo-rag.

- *To decide:* Look at the name of the baseline and at its folder: Pharo does not find it in this version.
  - The resolver says: github://pharo-llm/pharo-rag v1.0.0 has no BaselineOfRAG in RAG v1.0.0.

### pharo-nosql/voyage v3.1

[pharo-nosql/voyage](https://github.com/pharo-nosql/voyage) stops 1 project: pharo-nosql/voyage.

- Write `github://pharo-contributions/SimpleRene:v1.0.0` instead of `github://pharo-contributions/SimpleRene`.
  - [pharo-nosql/voyage v3.1, line 6](https://github.com/pharo-nosql/voyage/blob/v3.1/mc/BaselineOfVoyage.package/BaselineOfVoyage.class/instance/simpleRene..st#L6) asks for it: `repository: 'github://pharo-contributions/SimpleRene';`

### pharo-project/pharo-llvmDisassembler, which has no version

[pharo-project/pharo-llvmDisassembler](https://github.com/pharo-project/pharo-llvmDisassembler) stops 1 project: pharo-project/pharo-vm.

- Publish a first version, such as `v1.0.0`, from the branch `master`. A baseline can name only a version.
  - [pharo-project/pharo-vm v12.0.0, line 35](https://github.com/pharo-project/pharo-vm/blob/v12.0.0/smalltalksrc/BaselineOfVMMaker/BaselineOfVMMaker.class.st#L35) asks for it: `spec repository: 'github://pharo-project/pharo-llvmDisassembler' ].`

### pharo-project/pharo-unicorn, which has no version

[pharo-project/pharo-unicorn](https://github.com/pharo-project/pharo-unicorn) stops 1 project: pharo-project/pharo-vm.

- Publish a first version, such as `v1.0.0`, from the branch `unicorn2`. A baseline can name only a version.
  - [pharo-project/pharo-vm v12.0.0, line 33](https://github.com/pharo-project/pharo-vm/blob/v12.0.0/smalltalksrc/BaselineOfVMMaker/BaselineOfVMMaker.class.st#L33) asks for it: `spec repository: 'github://pharo-project/pharo-unicorn:unicorn2' ].`

### pharo-project/pharo-vm v12.0.0

[pharo-project/pharo-vm](https://github.com/pharo-project/pharo-vm) stops 1 project: pharo-project/pharo-vm.

- Write `github://evref-inria/pharo-opal-simd-bytecode:v1.0.0` instead of `github://evref-inria/pharo-opal-simd-bytecode:main`.
  - [pharo-project/pharo-vm v12.0.0, line 37](https://github.com/pharo-project/pharo-vm/blob/v12.0.0/smalltalksrc/BaselineOfVMMaker/BaselineOfVMMaker.class.st#L37) asks for it: `spec repository: 'github://evref-inria/pharo-opal-simd-bytecode:main' ].`
- Write `github://guillep/SmaCC:v1.0.0` instead of `github://guillep/SmaCC`.
  - [pharo-project/pharo-vm v12.0.0, line 31](https://github.com/pharo-project/pharo-vm/blob/v12.0.0/smalltalksrc/BaselineOfVMMaker/BaselineOfVMMaker.class.st#L31) asks for it: `repository: 'github://guillep/SmaCC' ].`
- Write `github://pharo-project/pharo-llvmDisassembler:v1.0.0` instead of `github://pharo-project/pharo-llvmDisassembler`.
  - [pharo-project/pharo-vm v12.0.0, line 35](https://github.com/pharo-project/pharo-vm/blob/v12.0.0/smalltalksrc/BaselineOfVMMaker/BaselineOfVMMaker.class.st#L35) asks for it: `spec repository: 'github://pharo-project/pharo-llvmDisassembler' ].`
- Write `github://pharo-project/pharo-unicorn:v1.0.0` instead of `github://pharo-project/pharo-unicorn:unicorn2`.
  - [pharo-project/pharo-vm v12.0.0, line 33](https://github.com/pharo-project/pharo-vm/blob/v12.0.0/smalltalksrc/BaselineOfVMMaker/BaselineOfVMMaker.class.st#L33) asks for it: `spec repository: 'github://pharo-project/pharo-unicorn:unicorn2' ].`

### pharo-project/pharo-vm v9.0.22

[pharo-project/pharo-vm](https://github.com/pharo-project/pharo-vm) stops 1 project: pharo-project/PharoBootstrap.

- Write `github://guillep/pharo-llvmDisassembler:v1.0.0` instead of `github://guillep/pharo-llvmDisassembler`.
  - [pharo-project/pharo-vm v9.0.22, line 28](https://github.com/pharo-project/pharo-vm/blob/v9.0.22/smalltalksrc/BaselineOfVMMaker/BaselineOfVMMaker.class.st#L28) asks for it: `spec repository: 'github://guillep/pharo-llvmDisassembler' ].`
  - `v12.0.0` of VMMaker does not have this fault any more.
- Write `github://guillep/pharo-unicorn:v1.0.0` instead of `github://guillep/pharo-unicorn`.
  - [pharo-project/pharo-vm v9.0.22, line 26](https://github.com/pharo-project/pharo-vm/blob/v9.0.22/smalltalksrc/BaselineOfVMMaker/BaselineOfVMMaker.class.st#L26) asks for it: `spec repository: 'github://guillep/pharo-unicorn' ].`
  - `v12.0.0` of VMMaker does not have this fault any more.

### pharo-pulsar/pulsar v0.1.6

[pharo-pulsar/pulsar](https://github.com/pharo-pulsar/pulsar) stops 1 project: pharo-pulsar/pulsar.

- *To decide:* Ask for a repository that everybody can read.
  - The resolver says: github://estebanlm/linden: Error: estebanlm/linden: there is no such public repository in Pulsar v0.1.6.
  - [pharo-pulsar/pulsar v0.1.6, line 58](https://github.com/pharo-pulsar/pulsar/blob/v0.1.6/src/BaselineOfPulsar/BaselineOfPulsar.class.st#L58) asks for it: `spec repository: 'github://estebanlm/linden' ]`
- Write `github://estebanlm/MCP:v1.0.0/src` instead of `github://estebanlm/MCP:main/src`.
  - [pharo-pulsar/pulsar v0.1.6, line 67](https://github.com/pharo-pulsar/pulsar/blob/v0.1.6/src/BaselineOfPulsar/BaselineOfPulsar.class.st#L67) asks for it: `repository: 'github://estebanlm/MCP:main/src';`
- Write `github://estebanlm/Spec-LibAdwaita:v1.0.0` instead of `github://estebanlm/Spec-LibAdwaita:main`.
  - [pharo-pulsar/pulsar v0.1.6, line 12](https://github.com/pharo-pulsar/pulsar/blob/v0.1.6/src/BaselineOfPulsar/BaselineOfPulsar.class.st#L12) asks for it: `spec repository: 'github://estebanlm/Spec-LibAdwaita:main' ]`
- Write `github://estebanlm/Spec-VTE:v0.1.1/src` instead of `github://estebanlm/Spec-VTE:main/src`.
  - [pharo-pulsar/pulsar v0.1.6, line 83](https://github.com/pharo-pulsar/pulsar/blob/v0.1.6/src/BaselineOfPulsar/BaselineOfPulsar.class.st#L83) asks for it: `spec repository: 'github://estebanlm/Spec-VTE:main/src' ]`

### pharo-spec/gtk-bindings, which has no version

[pharo-spec/gtk-bindings](https://github.com/pharo-spec/gtk-bindings) stops 1 project: pharo-pulsar/pulsar.

- Publish a first version, such as `v1.0.0`, from the branch `main`. A baseline can name only a version.
  - [estebanlm/Spec-VTE v0.2, line 25](https://github.com/estebanlm/Spec-VTE/blob/v0.2/src/BaselineOfVte/BaselineOfVte.class.st#L25) asks for it: `repository: 'github://pharo-spec/gtk-bindings';`
- *To decide:* Repair the baseline: it does not run.
  - The resolver says: Undeclared variable named GtkMainThreadRunner in installRunner in Gtk v1.0.0.
  - [pharo-spec/gtk-bindings main, line 82](https://github.com/pharo-spec/gtk-bindings/blob/main/src/BaselineOfGtk/BaselineOfGtk.class.st#L82) does not run: `put: GtkMainThreadRunner uniqueInstance`

### pharo-spec/NewTools-DocumentBrowser v1.1.1

[pharo-spec/NewTools-DocumentBrowser](https://github.com/pharo-spec/NewTools-DocumentBrowser) stops 1 project: pharo-spec/NewTools-DocumentBrowser.

- *To decide:* The repository has versions, but this Pharo does not read them. The repair is in Pharo, or this project is not needed here.
  - The resolver says: 'github://pharo-vcs/iceberg:Pharo15' has no versions; take it in dev mode (--dev) in NewToolsDocumentBrowser v1.1.1.
  - [pharo-spec/NewTools-DocumentBrowser v1.1.1, line 21](https://github.com/pharo-spec/NewTools-DocumentBrowser/blob/v1.1.1/src/BaselineOfNewToolsDocumentBrowser/BaselineOfNewToolsDocumentBrowser.class.st#L21) asks for it: `baseline: 'Iceberg'`
- Write `github://pillar-markup/Microdown:v2.13.1/src` instead of `github://pillar-markup/Microdown:Pharo15/src`.
  - [pharo-spec/NewTools-DocumentBrowser v1.1.1, line 15](https://github.com/pharo-spec/NewTools-DocumentBrowser/blob/v1.1.1/src/BaselineOfNewToolsDocumentBrowser/BaselineOfNewToolsDocumentBrowser.class.st#L15) asks for it: `baseline: 'Microdown'`

### pharo-spec/Spec-Gtk, which has no version

[pharo-spec/Spec-Gtk](https://github.com/pharo-spec/Spec-Gtk) stops 1 project: pharo-pulsar/pulsar.

- Publish a first version, such as `v1.0.0`, from the branch `main`. A baseline can name only a version.
  - [estebanlm/Spec-LibAdwaita main, line 24](https://github.com/estebanlm/Spec-LibAdwaita/blob/main/src/BaselineOfAdwaita/BaselineOfAdwaita.class.st#L24) asks for it: `with: [ spec repository: 'github://pharo-spec/Spec-Gtk' ]`
- Write `github://pharo-spec/gtk-bindings:v1.0.0/src` instead of `github://pharo-spec/gtk-bindings/src`.
  - [pharo-spec/Spec-Gtk main, line 73](https://github.com/pharo-spec/Spec-Gtk/blob/main/src/BaselineOfSpecGtk/BaselineOfSpecGtk.class.st#L73) asks for it: `repository: 'github://pharo-spec/gtk-bindings/src';`
- Write `github://pharo-spec/gtk-bindings:v1.0.0/src` instead of `github://pharo-spec/gtk-bindings:main/src`.
  - [pharo-spec/Spec-Gtk main, line 53](https://github.com/pharo-spec/Spec-Gtk/blob/main/src/BaselineOfSpecGtk/BaselineOfSpecGtk.class.st#L53) asks for it: `repository: 'github://pharo-spec/gtk-bindings:main/src';`
  - [pharo-spec/Spec-Gtk main, line 63](https://github.com/pharo-spec/Spec-Gtk/blob/main/src/BaselineOfSpecGtk/BaselineOfSpecGtk.class.st#L63) asks for it: `repository: 'github://pharo-spec/gtk-bindings:main/src';`

### pharo-vcs/github-api v1.0.0

[pharo-vcs/github-api](https://github.com/pharo-vcs/github-api) stops 1 project: pharo-vcs/github-api.

- *To decide:* Declare `ZTimestamp`, or remove this name.
  - The resolver says: project group, or package named: 'ZTimestamp' not found when used in requires: or includes: field of package: 'GithubAPI' of BaselineOfGithubAPI. in GithubAPI v1.0.0.
  - [pharo-vcs/github-api v1.0.0, line 11](https://github.com/pharo-vcs/github-api/blob/v1.0.0/BaselineOfGithubAPI.package/BaselineOfGithubAPI.class/instance/baseline..st#L11) asks for it: `spec package: #GithubAPI with: [ spec requires: #('ZTimestamp') ] ]`
  - [pharo-vcs/github-api v1.0.0, line 7](https://github.com/pharo-vcs/github-api/blob/v1.0.0/BaselineOfGithubAPI.package/BaselineOfGithubAPI.class/instance/baseline..st#L7) asks for it: `configuration: 'ZTimestamp'`
  - [pharo-vcs/github-api v1.0.0, line 14](https://github.com/pharo-vcs/github-api/blob/v1.0.0/BaselineOfGithubAPI/BaselineOfGithubAPI.class.st#L14) asks for it: `baseline: 'ZTimestamp'`

### pharo-vcs/iceberg v2.5.2

[pharo-vcs/iceberg](https://github.com/pharo-vcs/iceberg) stops 1 project: pharo-vcs/iceberg.

- *To decide:* The repository has versions, but this Pharo does not read them. The repair is in Pharo, or this project is not needed here.
  - The resolver says: 'github://pharo-vcs/iceberg:v2.5.2' has no versions; take it in dev mode (--dev).

### PolyMathOrg/DataFrame v2.0

[PolyMathOrg/DataFrame](https://github.com/PolyMathOrg/DataFrame) stops 1 project: pharo-ai/ai.

- Write `github://svenvc/NeoCSV:v16/repository` instead of `github://svenvc/NeoCSV/repository`.
  - [PolyMathOrg/DataFrame v2.0, line 37](https://github.com/PolyMathOrg/DataFrame/blob/v2.0/src/BaselineOfDataFrame/BaselineOfDataFrame.class.st#L37) asks for it: `with: [ spec repository: 'github://svenvc/NeoCSV/repository' ].`

### PolyMathOrg/PolyMath v1.0.5

[PolyMathOrg/PolyMath](https://github.com/PolyMathOrg/PolyMath) stops 1 project: pharo-ai/ai.

- Write `github://pharo-contributions/XML-XMLWriter:2.9.0/src` instead of `github://pharo-contributions/XML-XMLWriter:2.9.x/src`.
  - [PolyMathOrg/PolyMath v1.0.5, line 31](https://github.com/PolyMathOrg/PolyMath/blob/v1.0.5/src/BaselineOfPolyMath/BaselineOfPolyMath.class.st#L31) asks for it: `repository: 'github://pharo-contributions/XML-XMLWriter:2.9.x/src' ].`

### SeasideSt/Seaside-old v3.1.3

[SeasideSt/Seaside-old](https://github.com/SeasideSt/Seaside-old) stops 1 project: SeasideSt/Seaside-old.

- *To decide:* Declare `Seaside-Pharo-Development`, or remove this name.
  - The resolver says: project group, or package named: 'Seaside-Pharo-Development' not found when used in requires: or includes: field of package: 'Seaside-Tests-Pharo-Development' of BaselineOfSeaside3. in Seaside3 v3.1.3.
  - [SeasideSt/Seaside-old v3.1.3, line 10](https://github.com/SeasideSt/Seaside-old/blob/v3.1.3/repository/BaselineOfSeaside3.package/BaselineOfSeaside3.class/instance/baselinepharo..st#L10) asks for it: `spec includes: #('Seaside-Pharo-Development' ). ];`
  - [SeasideSt/Seaside-old v3.1.3, line 33](https://github.com/SeasideSt/Seaside-old/blob/v3.1.3/repository/BaselineOfSeaside3.package/BaselineOfSeaside3.class/instance/baselinepharo..st#L33) asks for it: `spec requires: #('Seaside-Tests-Development' 'Seaside-Pharo-Development' ). ];`
  - [SeasideSt/Seaside-old v3.1.3, line 49](https://github.com/SeasideSt/Seaside-old/blob/v3.1.3/repository/BaselineOfSeaside3.package/BaselineOfSeaside3.class/instance/baselinepharo..st#L49) asks for it: `package: 'Seaside-Pharo-Development' with: [`

## What Pharo itself holds

This Pharo already has these projects, but at no version. The new version selection
then refuses to load a version of them. Their repairs are in Pharo, so the answers above
do not count them.

- Microdown, from `github://pillar-markup/Microdown:Pharo15/src`: needed by 6 projects.
- ClassAnnotation, from `pharo://`: needed by 5 projects.
- Commander, from `pharo://`: needed by 4 projects.
- RoassalLayouts, from `github://pharo-graphics/RoassalLayouts:Pharo15/src`: needed by 3 projects.
- Beacon, from `pharo://`: needed by 2 projects.
- Calypso, from `pharo://`: needed by 2 projects.
- Clap, from `pharo://`: needed by 2 projects.
- Roassal, from `github://pharo-graphics/Roassal:Pharo15/src`: needed by 2 projects.
- Sindarin, from `github://pharo-spec/ScriptableDebugger:Pharo15/src`: needed by 2 projects.
- SpecCore, from `github://pharo-spec/Spec:Pharo15/src`: needed by 2 projects.
- SystemCommands, from `pharo://`: needed by 2 projects.
- TaskIt, from `pharo://`: needed by 2 projects.
- BaseLibraries, from `pharo://`: needed by 1 project.
- Collections, from `pharo://`: needed by 1 project.
- Commander2, from `pharo://`: needed by 1 project.
- Debugging, from `pharo://`: needed by 1 project.
- FileSystem, from `pharo://`: needed by 1 project.
- Files, from `pharo://`: needed by 1 project.
- Hermes, from `pharo://`: needed by 1 project.
- Kernel, from `pharo://`: needed by 1 project.
- Monticello, from `pharo://`: needed by 1 project.
- NewTools, from `github://pharo-spec/NewTools:Pharo15/src`: needed by 1 project.
- NewToolsDocumentBrowser, from `github://pharo-spec/NewTools-DocumentBrowser:Pharo15/src`: needed by 1 project.
- Pharo, from `pharo://`: needed by 1 project.
- SUnit, from `pharo://`: needed by 1 project.
- Slot, from `pharo://`: needed by 1 project.
- Spec2, from `github://pharo-spec/Spec:Pharo15/src`: needed by 1 project.
- SystemBenchmark, from `pharo://`: needed by 1 project.
- Tonel, from `github://pharo-vcs/tonel:Pharo15`: needed by 1 project.
- UnifiedFFI, from `pharo://`: needed by 1 project.

## Not checked

- [pharo-contributions/ImageWorker](https://github.com/pharo-contributions/ImageWorker): It has no baseline
- [pharo-llm/pygments-pharo-lexer](https://github.com/pharo-llm/pygments-pharo-lexer): It has no baseline
- [pharo-project/pharo-32to64-converter](https://github.com/pharo-project/pharo-32to64-converter): It has no baseline
- [pharo-project/pharo-icon-packs](https://github.com/pharo-project/pharo-icon-packs): It has no baseline
- [pharo-project/SDL2](https://github.com/pharo-project/SDL2): It has no baseline
- [pillar-markup/Atom-bundle](https://github.com/pillar-markup/Atom-bundle): It has no baseline
- [pillar-markup/Pillar.tmbundle](https://github.com/pillar-markup/Pillar.tmbundle): It has no baseline

## All that have a version

The ones that the most projects of the list need come first.

| Project | Version | Needed by | Answer |
| --- | --- | --- | --- |
| [pharo-contributions/OrderPreservingDictionary](https://github.com/pharo-contributions/OrderPreservingDictionary) | v1.6.2 | 21 | ready: it resolves as it is |
| [pharo-contributions/BitmapCharacterSet](https://github.com/pharo-contributions/BitmapCharacterSet) | v1.2.9 | 20 | ready: it resolves as it is |
| [pharo-contributions/XML-XMLWriter](https://github.com/pharo-contributions/XML-XMLWriter) | v3.1.3 | 20 | it resolves once the repairs are made |
| [pharo-contributions/XML-XMLParser](https://github.com/pharo-contributions/XML-XMLParser) | v3.6.3 | 19 | it resolves once the repairs are made |
| [pharo-contributions/pharo-unicode](https://github.com/pharo-contributions/pharo-unicode) | v1.1.0 | 10 | ready: it resolves as it is |
| [pharo-contributions/OSSubprocess](https://github.com/pharo-contributions/OSSubprocess) | v2.0.1 | 9 | ready: it resolves as it is |
| [pharo-graphics/Alexandrie](https://github.com/pharo-graphics/Alexandrie) | v2.12.0 | 9 | ready: it resolves as it is |
| [pharo-graphics/Bloc](https://github.com/pharo-graphics/Bloc) | v3.2.0 | 8 | ready: it resolves as it is |
| [pharo-contributions/XML-XMLParserHTML](https://github.com/pharo-contributions/XML-XMLParserHTML) | 1.6.0 | 5 | it resolves once the repairs are made |
| [pharo-contributions/Athens-SVG](https://github.com/pharo-contributions/Athens-SVG) | v1.0.0 | 4 | it resolves once the repairs are made |
| [pharo-contributions/Spec70Compatibility](https://github.com/pharo-contributions/Spec70Compatibility) | v1.0.0 | 4 | ready: it resolves as it is |
| [pharo-graphics/NumericScales](https://github.com/pharo-graphics/NumericScales) | v1.03 | 4 | ready: it resolves as it is |
| [pharo-graphics/RoassalLayouts](https://github.com/pharo-graphics/RoassalLayouts) | v1.2.0 | 4 | ready: it resolves as it is |
| [pharo-graphics/RTree](https://github.com/pharo-graphics/RTree) | v1.02 | 4 | ready: it resolves as it is |
| [pharo-ide/ClassAnnotation](https://github.com/pharo-ide/ClassAnnotation) | v0.4.0 | 4 | ready: it resolves as it is |
| [pillar-markup/Microdown](https://github.com/pillar-markup/Microdown) | v2.13.1 | 4 | it resolves once the repairs are made |
| [pharo-graphics/Album](https://github.com/pharo-graphics/Album) | v0.13.0 | 3 | ready: it resolves as it is |
| [pharo-graphics/Roassal](https://github.com/pharo-graphics/Roassal) | v1.7.7 | 3 | ready: it resolves as it is |
| [pharo-ide/Commander](https://github.com/pharo-ide/Commander) | v0.8.1 | 3 | ready: it resolves as it is |
| [pharo-ide/ObjectTravel](https://github.com/pharo-ide/ObjectTravel) | v1.0.4 | 3 | ready: it resolves as it is |
| [pharo-ide/TCPServer](https://github.com/pharo-ide/TCPServer) | v1.0.2 | 3 | ready: it resolves as it is |
| [pharo-ai/graph-algorithms](https://github.com/pharo-ai/graph-algorithms) | v1.2.10 | 2 | ready: it resolves as it is |
| [pharo-graphics/Toplo](https://github.com/pharo-graphics/Toplo) | v0.13.0 | 2 | ready: it resolves as it is |
| [pharo-ide/Basys](https://github.com/pharo-ide/Basys) | v2.0.1 | 2 | ready: it resolves as it is |
| [pharo-ide/Ghost](https://github.com/pharo-ide/Ghost) | v7.0.1 | 2 | ready: it resolves as it is |
| [pharo-ide/ObjectStatistics](https://github.com/pharo-ide/ObjectStatistics) | v2.0.1 | 2 | ready: it resolves as it is |
| [pharo-ide/ReadWriteLock](https://github.com/pharo-ide/ReadWriteLock) | v3.0.0 | 2 | ready: it resolves as it is |
| [pharo-ide/SystemCommands](https://github.com/pharo-ide/SystemCommands) | v0.12.2 | 2 | ready: it resolves as it is |
| [pharo-ide/TostSerializer](https://github.com/pharo-ide/TostSerializer) | v2.0.1 | 2 | ready: it resolves as it is |
| [pharo-rdbms/glorp](https://github.com/pharo-rdbms/glorp) | v9.0.8 | 2 | ready: it resolves as it is |
| [SeasideSt/Grease](https://github.com/SeasideSt/Grease) | v1.19.3 | 2 | ready: it resolves as it is |
| [pharo-ai/metrics](https://github.com/pharo-ai/metrics) | v1.0.0 | 1 | it resolves once the repairs are made |
| [pharo-ai/moose-linear-algebra](https://github.com/pharo-ai/moose-linear-algebra) | v1.0.0 | 1 | ready: it resolves as it is |
| [pharo-contributions/clap-st](https://github.com/pharo-contributions/clap-st) | 0.1 | 1 | ready: it resolves as it is |
| [pharo-contributions/CollectionExtensions](https://github.com/pharo-contributions/CollectionExtensions) | v1.0.1 | 1 | ready: it resolves as it is |
| [pharo-contributions/Cryptography](https://github.com/pharo-contributions/Cryptography) | 0.5 | 1 | ready: it resolves as it is |
| [pharo-contributions/ImageWorker](https://github.com/pharo-contributions/ImageWorker) | 1.09 | 1 | the check could not be done |
| [pharo-contributions/OSWinSubprocess](https://github.com/pharo-contributions/OSWinSubprocess) | v1.1.1 | 1 | ready: it resolves as it is |
| [pharo-contributions/Stylesheet](https://github.com/pharo-contributions/Stylesheet) | v1.0.2 | 1 | ready: it resolves as it is |
| [pharo-graphics/Spec-Toplo](https://github.com/pharo-graphics/Spec-Toplo) | v0.11.0 | 1 | a person must decide about a repair |
| [pharo-ide/Calypso](https://github.com/pharo-ide/Calypso) | v0.16.5 | 1 | ready: it resolves as it is |
| [pharo-ide/Seamless](https://github.com/pharo-ide/Seamless) | v4.0.0 | 1 | it resolves once the repairs are made |
| [pharo-llm/pharo-infer](https://github.com/pharo-llm/pharo-infer) | v1.0.0 | 1 | ready: it resolves as it is |
| [pharo-llm/pharo-mcp](https://github.com/pharo-llm/pharo-mcp) | v1.0.14 | 1 | ready: it resolves as it is |
| [pharo-nosql/mongotalk](https://github.com/pharo-nosql/mongotalk) | v1.9.5 | 1 | ready: it resolves as it is |
| [pharo-project/hermes](https://github.com/pharo-project/hermes) | v3.1.3 | 1 | ready: it resolves as it is |
| [pharo-vcs/tonel](https://github.com/pharo-vcs/tonel) | v1.2.1 | 1 | ready: it resolves as it is |
| [pillar-markup/pillar](https://github.com/pillar-markup/pillar) | v12.0.0 | 1 | it resolves once the repairs are made |
| [pharo-ai/a-priori](https://github.com/pharo-ai/a-priori) | v1.0.0 | 0 | it resolves once the repairs are made |
| [pharo-ai/ai](https://github.com/pharo-ai/ai) | v0.8.0 | 0 | it resolves once the repairs are made |
| [pharo-ai/data-imputers](https://github.com/pharo-ai/data-imputers) | v1.0.1 | 0 | ready: it resolves as it is |
| [pharo-ai/data-partitioners](https://github.com/pharo-ai/data-partitioners) | v1.1.0 | 0 | ready: it resolves as it is |
| [pharo-ai/data-preprocessing](https://github.com/pharo-ai/data-preprocessing) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-ai/hierarchical-clustering](https://github.com/pharo-ai/hierarchical-clustering) | v2.0.0 | 0 | ready: it resolves as it is |
| [pharo-cig/pharo-archive](https://github.com/pharo-cig/pharo-archive) | v1.0 | 0 | ready: it resolves as it is |
| [pharo-cig/pharo-fontconfig](https://github.com/pharo-cig/pharo-fontconfig) | v1.0 | 0 | ready: it resolves as it is |
| [pharo-cig/pharo-libbson](https://github.com/pharo-cig/pharo-libbson) | v1.0.1 | 0 | ready: it resolves as it is |
| [pharo-cig/pharo-libmongoc](https://github.com/pharo-cig/pharo-libmongoc) | v2.0 | 0 | ready: it resolves as it is |
| [pharo-cig/pharo-librsvg](https://github.com/pharo-cig/pharo-librsvg) | v1.0.1 | 0 | ready: it resolves as it is |
| [pharo-cig/pharo-openssl](https://github.com/pharo-cig/pharo-openssl) | v1.0 | 0 | ready: it resolves as it is |
| [pharo-cig/pharo-resvg](https://github.com/pharo-cig/pharo-resvg) | v1.0 | 0 | ready: it resolves as it is |
| [pharo-cig/UnifiedFFI](https://github.com/pharo-cig/UnifiedFFI) | v1.2.1 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-Array2D](https://github.com/pharo-containers/Containers-Array2D) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-AVLTree](https://github.com/pharo-containers/Containers-AVLTree) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-BinaryIndexedTree](https://github.com/pharo-containers/Containers-BinaryIndexedTree) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-BinarySearchTree](https://github.com/pharo-containers/Containers-BinarySearchTree) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-BPlusTree](https://github.com/pharo-containers/Containers-BPlusTree) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-BTree](https://github.com/pharo-containers/Containers-BTree) | v2.0.0 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-Buffer](https://github.com/pharo-containers/Containers-Buffer) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-ChainedDictionary](https://github.com/pharo-containers/Containers-ChainedDictionary) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-Deque](https://github.com/pharo-containers/Containers-Deque) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-HashTable](https://github.com/pharo-containers/Containers-HashTable) | v1.0.2 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-KDTree](https://github.com/pharo-containers/Containers-KDTree) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-KeyedTree](https://github.com/pharo-containers/Containers-KeyedTree) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-OrderedSet](https://github.com/pharo-containers/Containers-OrderedSet) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-OrderPreservingDictionary](https://github.com/pharo-containers/Containers-OrderPreservingDictionary) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-PersistentArray](https://github.com/pharo-containers/Containers-PersistentArray) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-PriorityQueue](https://github.com/pharo-containers/Containers-PriorityQueue) | v1.0.1 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-Queue](https://github.com/pharo-containers/Containers-Queue) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-RedBlackTree](https://github.com/pharo-containers/Containers-RedBlackTree) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-RTree](https://github.com/pharo-containers/Containers-RTree) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-RunArray](https://github.com/pharo-containers/Containers-RunArray) | v1.0.1 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-SmallOrderedSet](https://github.com/pharo-containers/Containers-SmallOrderedSet) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-Stack](https://github.com/pharo-containers/Containers-Stack) | v1.0.1 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-Trie](https://github.com/pharo-containers/Containers-Trie) | v1.0.1 | 0 | ready: it resolves as it is |
| [pharo-containers/Containers-UniqueOrdered](https://github.com/pharo-containers/Containers-UniqueOrdered) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-containers/Hashtable](https://github.com/pharo-containers/Hashtable) | v1.0.5 | 0 | ready: it resolves as it is |
| [pharo-contributions/Artefact](https://github.com/pharo-contributions/Artefact) | v1.0.3 | 0 | it resolves once the repairs are made |
| [pharo-contributions/CSSParser](https://github.com/pharo-contributions/CSSParser) | 1.0.0 | 0 | ready: it resolves as it is |
| [pharo-contributions/DeepTraverser](https://github.com/pharo-contributions/DeepTraverser) | v1.0.3 | 0 | ready: it resolves as it is |
| [pharo-contributions/file-dialog-transfered-to-newtools](https://github.com/pharo-contributions/file-dialog-transfered-to-newtools) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-contributions/Gettext](https://github.com/pharo-contributions/Gettext) | 2.2 | 0 | ready: it resolves as it is |
| [pharo-contributions/Hashtable](https://github.com/pharo-contributions/Hashtable) | v1.0.5 | 0 | ready: it resolves as it is |
| [pharo-contributions/Interactions](https://github.com/pharo-contributions/Interactions) | v0.1 | 0 | ready: it resolves as it is |
| [pharo-contributions/mutalk](https://github.com/pharo-contributions/mutalk) | v3.0.8 | 0 | ready: it resolves as it is |
| [pharo-contributions/pharo-talents](https://github.com/pharo-contributions/pharo-talents) | v4.0.1 | 0 | ready: it resolves as it is |
| [pharo-contributions/Scheduler](https://github.com/pharo-contributions/Scheduler) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-contributions/SingularizePluralize](https://github.com/pharo-contributions/SingularizePluralize) | v1.2 | 0 | ready: it resolves as it is |
| [pharo-contributions/taskit](https://github.com/pharo-contributions/taskit) | v1.2.0 | 0 | ready: it resolves as it is |
| [pharo-contributions/TheNoteTaker](https://github.com/pharo-contributions/TheNoteTaker) | v1.0.0 | 0 | it resolves once the repairs are made |
| [pharo-contributions/XML-Pastell](https://github.com/pharo-contributions/XML-Pastell) | 1.6.0 | 0 | it resolves once the repairs are made |
| [pharo-contributions/XML-XMLParserStAX](https://github.com/pharo-contributions/XML-XMLParserStAX) | 1.4.0 | 0 | it resolves once the repairs are made |
| [pharo-contributions/XML-XPath](https://github.com/pharo-contributions/XML-XPath) | v2.3.0 | 0 | it resolves once the repairs are made |
| [pharo-graphics/Laymina](https://github.com/pharo-graphics/Laymina) | v1.0.0 | 0 | ready: it resolves as it is |
| [pharo-graphics/Miroplo](https://github.com/pharo-graphics/Miroplo) | v0.9.1 | 0 | it resolves once the repairs are made |
| [pharo-graphics/PharoSDL3](https://github.com/pharo-graphics/PharoSDL3) | v0.6.0 | 0 | ready: it resolves as it is |
| [pharo-graphics/RoassalExporters](https://github.com/pharo-graphics/RoassalExporters) | v1.02 | 0 | it resolves once the repairs are made |
| [pharo-ide/ObjectPool](https://github.com/pharo-ide/ObjectPool) | v1.0.3 | 0 | ready: it resolves as it is |
| [pharo-ide/TelePharo](https://github.com/pharo-ide/TelePharo) | v0.5.2 | 0 | it resolves once the repairs are made |
| [pharo-llm/chatpharo](https://github.com/pharo-llm/chatpharo) | v1.6.0 | 0 | a person must decide about a repair |
| [pharo-llm/pharo-acp](https://github.com/pharo-llm/pharo-acp) | v1.0.4 | 0 | ready: it resolves as it is |
| [pharo-llm/pharo-llmstudio](https://github.com/pharo-llm/pharo-llmstudio) | v1.1.2 | 0 | ready: it resolves as it is |
| [pharo-llm/pharo-rag](https://github.com/pharo-llm/pharo-rag) | v1.0.0 | 0 | a person must decide about a repair |
| [pharo-llm/pygments-pharo-lexer](https://github.com/pharo-llm/pygments-pharo-lexer) | v0.1.0 | 0 | the check could not be done |
| [pharo-nosql/OmniBase](https://github.com/pharo-nosql/OmniBase) | v1.6 | 0 | it resolves once the repairs are made |
| [pharo-nosql/voyage](https://github.com/pharo-nosql/voyage) | v3.0.1 | 0 | it resolves once the repairs are made |
| [pharo-pkg/PakbotTestExample](https://github.com/pharo-pkg/PakbotTestExample) | 2.0 | 0 | ready: it resolves as it is |
| [pharo-pkg/pharo-counter](https://github.com/pharo-pkg/pharo-counter) | 1.0 | 0 | ready: it resolves as it is |
| [pharo-project/PermSpaceSupport](https://github.com/pharo-project/PermSpaceSupport) | v1.1.0 | 0 | ready: it resolves as it is |
| [pharo-project/pharo](https://github.com/pharo-project/pharo) | v14.0.0 | 0 | ready: it resolves as it is |
| [pharo-project/pharo-32to64-converter](https://github.com/pharo-project/pharo-32to64-converter) | v1.0.0 | 0 | the check could not be done |
| [pharo-project/pharo-beacon](https://github.com/pharo-project/pharo-beacon) | v1.4 | 0 | ready: it resolves as it is |
| [pharo-project/pharo-icon-packs](https://github.com/pharo-project/pharo-icon-packs) | v1.0.3-svgPack | 0 | the check could not be done |
| [pharo-project/pharo-launcher](https://github.com/pharo-project/pharo-launcher) | 3.4.5 | 0 | it resolves once the repairs are made |
| [pharo-project/pharo-vm](https://github.com/pharo-project/pharo-vm) | v12.0.0 | 0 | it resolves once the repairs are made |
| [pharo-project/PharoBootstrap](https://github.com/pharo-project/PharoBootstrap) | v2.0.1 | 0 | it resolves once the repairs are made |
| [pharo-project/SDL2](https://github.com/pharo-project/SDL2) | v2.0.12 | 0 | the check could not be done |
| [pharo-project/SubProcess](https://github.com/pharo-project/SubProcess) | v1.0.1 | 0 | ready: it resolves as it is |
| [pharo-project/threadedFFI-Plugin](https://github.com/pharo-project/threadedFFI-Plugin) | v1.4.0 | 0 | ready: it resolves as it is |
| [pharo-pulsar/pulsar](https://github.com/pharo-pulsar/pulsar) | v0.1.6 | 0 | a person must decide about a repair |
| [pharo-rdbms/Pharo-MySQL](https://github.com/pharo-rdbms/Pharo-MySQL) | v1.0 | 0 | it resolves once the repairs are made |
| [pharo-rdbms/Pharo-SQLite3](https://github.com/pharo-rdbms/Pharo-SQLite3) | v2.2.8 | 0 | ready: it resolves as it is |
| [pharo-spec/ColorPicker](https://github.com/pharo-spec/ColorPicker) | v1.0.0 | 0 | it resolves once the repairs are made |
| [pharo-spec/Commander2](https://github.com/pharo-spec/Commander2) | v2.1.0 | 0 | ready: it resolves as it is |
| [pharo-spec/NewTools](https://github.com/pharo-spec/NewTools) | v0.11.1 | 0 | it resolves once the repairs are made |
| [pharo-spec/NewTools-Baseliner](https://github.com/pharo-spec/NewTools-Baseliner) | v1.0.1 | 0 | ready: it resolves as it is |
| [pharo-spec/NewTools-DocumentBrowser](https://github.com/pharo-spec/NewTools-DocumentBrowser) | v1.1.1 | 0 | a person must decide about a repair |
| [pharo-spec/NewTools-WelcomeBrowser](https://github.com/pharo-spec/NewTools-WelcomeBrowser) | v1.1.0 | 0 | it resolves once the repairs are made |
| [pharo-spec/ScriptableDebugger](https://github.com/pharo-spec/ScriptableDebugger) | v1.0.2 | 0 | ready: it resolves as it is |
| [pharo-spec/Spec](https://github.com/pharo-spec/Spec) | v2.0.7 | 0 | ready: it resolves as it is |
| [pharo-vcs/github-api](https://github.com/pharo-vcs/github-api) | v1.0.0 | 0 | a person must decide about a repair |
| [pharo-vcs/iceberg](https://github.com/pharo-vcs/iceberg) | v2.5.2 | 0 | a person must decide about a repair |
| [pharo-vcs/test-noproject-nosource-noproperties-filetree](https://github.com/pharo-vcs/test-noproject-nosource-noproperties-filetree) | 1.2.3 | 0 | ready: it resolves as it is |
| [pharo-vcs/test-noproject-nosource-properties-filetree](https://github.com/pharo-vcs/test-noproject-nosource-properties-filetree) | 1.2.3 | 0 | ready: it resolves as it is |
| [pharo-vcs/test-noProject-noSource-properties-tonel](https://github.com/pharo-vcs/test-noProject-noSource-properties-tonel) | 1.2.3 | 0 | ready: it resolves as it is |
| [pharo-vcs/test-noproject-source-noproperties-filetree](https://github.com/pharo-vcs/test-noproject-source-noproperties-filetree) | 1.2.3 | 0 | ready: it resolves as it is |
| [pharo-vcs/test-noproject-source-properties-filetree](https://github.com/pharo-vcs/test-noproject-source-properties-filetree) | 1.2.3 | 0 | ready: it resolves as it is |
| [pharo-vcs/test-noproject-source-properties-tonel](https://github.com/pharo-vcs/test-noproject-source-properties-tonel) | 1.2.3 | 0 | ready: it resolves as it is |
| [pharo-vcs/test-project-nosource-properties-filetree](https://github.com/pharo-vcs/test-project-nosource-properties-filetree) | 1.2.3 | 0 | ready: it resolves as it is |
| [pharo-vcs/test-project-nosource-properties-tonel](https://github.com/pharo-vcs/test-project-nosource-properties-tonel) | 1.2.3 | 0 | ready: it resolves as it is |
| [pharo-vcs/test-project-source-properties-filetree](https://github.com/pharo-vcs/test-project-source-properties-filetree) | 1.2.3 | 0 | ready: it resolves as it is |
| [pharo-vcs/test-project-source-properties-tonel](https://github.com/pharo-vcs/test-project-source-properties-tonel) | 1.2.3 | 0 | ready: it resolves as it is |
| [pillar-markup/Atom-bundle](https://github.com/pillar-markup/Atom-bundle) | v0.2.3 | 0 | the check could not be done |
| [pillar-markup/BeautifulComments](https://github.com/pillar-markup/BeautifulComments) | v1.0.1 | 0 | ready: it resolves as it is |
| [pillar-markup/Pillar.tmbundle](https://github.com/pillar-markup/Pillar.tmbundle) | v1.1.0 | 0 | the check could not be done |
| [SeasideSt/Seaside](https://github.com/SeasideSt/Seaside) | v3.6.0 | 0 | ready: it resolves as it is |
| [SeasideSt/Seaside-old](https://github.com/SeasideSt/Seaside-old) | v3.1.3 | 0 | a person must decide about a repair |

## Without a version

No baseline can ask for these projects before they publish a first version.

- [guillep/pharo-catalog](https://github.com/guillep/pharo-catalog)
- [guillep/pharo-release](https://github.com/guillep/pharo-release)
- [pharo-ai/awesome-pharo-ml](https://github.com/pharo-ai/awesome-pharo-ml)
- [pharo-ai/contour-plot](https://github.com/pharo-ai/contour-plot)
- [pharo-ai/data-generator](https://github.com/pharo-ai/data-generator)
- [pharo-ai/data-inspector](https://github.com/pharo-ai/data-inspector)
- [pharo-ai/datasets](https://github.com/pharo-ai/datasets)
- [pharo-ai/DatasetsFiles](https://github.com/pharo-ai/DatasetsFiles)
- [pharo-ai/decision-tree-model](https://github.com/pharo-ai/decision-tree-model)
- [pharo-ai/edit-distances](https://github.com/pharo-ai/edit-distances)
- [pharo-ai/external-dependencies](https://github.com/pharo-ai/external-dependencies)
- [pharo-ai/gaussian-mixture-model](https://github.com/pharo-ai/gaussian-mixture-model)
- [pharo-ai/image-segmentation](https://github.com/pharo-ai/image-segmentation)
- [pharo-ai/k-means](https://github.com/pharo-ai/k-means)
- [pharo-ai/k-nearest-neighbors](https://github.com/pharo-ai/k-nearest-neighbors)
- [pharo-ai/lapack](https://github.com/pharo-ai/lapack)
- [pharo-ai/linear-algebra](https://github.com/pharo-ai/linear-algebra)
- [pharo-ai/linear-models](https://github.com/pharo-ai/linear-models)
- [pharo-ai/linear-models-posts](https://github.com/pharo-ai/linear-models-posts)
- [pharo-ai/meta-heuristics](https://github.com/pharo-ai/meta-heuristics)
- [pharo-ai/naive-bayes-classifier](https://github.com/pharo-ai/naive-bayes-classifier)
- [pharo-ai/neural-network](https://github.com/pharo-ai/neural-network)
- [pharo-ai/ngram](https://github.com/pharo-ai/ngram)
- [pharo-ai/NgramModel](https://github.com/pharo-ai/NgramModel)
- [pharo-ai/nlp](https://github.com/pharo-ai/nlp)
- [pharo-ai/normalization](https://github.com/pharo-ai/normalization)
- [pharo-ai/open-ai](https://github.com/pharo-ai/open-ai)
- [pharo-ai/Polyglot](https://github.com/pharo-ai/Polyglot)
- [pharo-ai/spelling-correction](https://github.com/pharo-ai/spelling-correction)
- [pharo-ai/stopwords](https://github.com/pharo-ai/stopwords)
- [pharo-ai/support-vector-machines](https://github.com/pharo-ai/support-vector-machines)
- [pharo-ai/tf-idf](https://github.com/pharo-ai/tf-idf)
- [pharo-ai/viz](https://github.com/pharo-ai/viz)
- [pharo-ai/wiki](https://github.com/pharo-ai/wiki)
- [pharo-cig/pharo-cig](https://github.com/pharo-cig/pharo-cig)
- [pharo-cig/pharo-libcurl](https://github.com/pharo-cig/pharo-libcurl)
- [pharo-cig/pharo-libqrencode](https://github.com/pharo-cig/pharo-libqrencode)
- [pharo-cig/pharo-libsdl3](https://github.com/pharo-cig/pharo-libsdl3)
- [pharo-cig/pharo-libxml2](https://github.com/pharo-cig/pharo-libxml2)
- [pharo-cig/pharo-raylib](https://github.com/pharo-cig/pharo-raylib)
- [pharo-cig/pharo-sqlite3](https://github.com/pharo-cig/pharo-sqlite3)
- [pharo-completion/BigramCompletionSorter](https://github.com/pharo-completion/BigramCompletionSorter)
- [pharo-completion/camel-case-matching](https://github.com/pharo-completion/camel-case-matching)
- [pharo-completion/CompletionEvaluation](https://github.com/pharo-completion/CompletionEvaluation)
- [pharo-completion/group-entries](https://github.com/pharo-completion/group-entries)
- [pharo-completion/implicit-prefix-matching](https://github.com/pharo-completion/implicit-prefix-matching)
- [pharo-completion/TokenProcessor](https://github.com/pharo-completion/TokenProcessor)
- [pharo-completion/typo-tolerance](https://github.com/pharo-completion/typo-tolerance)
- [pharo-completion/UnigramCompletionSorter](https://github.com/pharo-completion/UnigramCompletionSorter)
- [pharo-completion/UnigramTableCreator](https://github.com/pharo-completion/UnigramTableCreator)
- [pharo-containers/Containers-PersistentQueue](https://github.com/pharo-containers/Containers-PersistentQueue)
- [pharo-containers/Containers-Treap](https://github.com/pharo-containers/Containers-Treap)
- [pharo-contributions/Autotest](https://github.com/pharo-contributions/Autotest)
- [pharo-contributions/ColorsExtensions](https://github.com/pharo-contributions/ColorsExtensions)
- [pharo-contributions/configurableFormatter](https://github.com/pharo-contributions/configurableFormatter)
- [pharo-contributions/Docker-Alpine](https://github.com/pharo-contributions/Docker-Alpine)
- [pharo-contributions/durden](https://github.com/pharo-contributions/durden)
- [pharo-contributions/EventRecorder](https://github.com/pharo-contributions/EventRecorder)
- [pharo-contributions/JNIPort](https://github.com/pharo-contributions/JNIPort)
- [pharo-contributions/LDAP](https://github.com/pharo-contributions/LDAP)
- [pharo-contributions/MethodProfiler](https://github.com/pharo-contributions/MethodProfiler)
- [pharo-contributions/MethodProxies](https://github.com/pharo-contributions/MethodProxies)
- [pharo-contributions/MicroUML](https://github.com/pharo-contributions/MicroUML)
- [pharo-contributions/Migrator](https://github.com/pharo-contributions/Migrator)
- [pharo-contributions/MonticelloBrowser](https://github.com/pharo-contributions/MonticelloBrowser)
- [pharo-contributions/pharo-coral](https://github.com/pharo-contributions/pharo-coral)
- [pharo-contributions/pharo-sound](https://github.com/pharo-contributions/pharo-sound)
- [pharo-contributions/Pharo-Spreadsheet](https://github.com/pharo-contributions/Pharo-Spreadsheet)
- [pharo-contributions/PharoDeprecations](https://github.com/pharo-contributions/PharoDeprecations)
- [pharo-contributions/PharoPeople](https://github.com/pharo-contributions/PharoPeople)
- [pharo-contributions/SimpleRene](https://github.com/pharo-contributions/SimpleRene)
- [pharo-contributions/Sound](https://github.com/pharo-contributions/Sound)
- [pharo-contributions/Soup](https://github.com/pharo-contributions/Soup)
- [pharo-contributions/taskit-actors](https://github.com/pharo-contributions/taskit-actors)
- [pharo-contributions/taskit-archetypes](https://github.com/pharo-contributions/taskit-archetypes)
- [pharo-contributions/taskit-debugger](https://github.com/pharo-contributions/taskit-debugger)
- [pharo-contributions/taskit-fork](https://github.com/pharo-contributions/taskit-fork)
- [pharo-contributions/taskit-shell](https://github.com/pharo-contributions/taskit-shell)
- [pharo-contributions/XML-XMLPullParser](https://github.com/pharo-contributions/XML-XMLPullParser)
- [pharo-graphics/Bloc-LegacyCode](https://github.com/pharo-graphics/Bloc-LegacyCode)
- [pharo-graphics/Bloc-Memory-Tutorial](https://github.com/pharo-graphics/Bloc-Memory-Tutorial)
- [pharo-graphics/BlocBenchs](https://github.com/pharo-graphics/BlocBenchs)
- [pharo-graphics/CoypuIDE](https://github.com/pharo-graphics/CoypuIDE)
- [pharo-graphics/Gtk3](https://github.com/pharo-graphics/Gtk3)
- [pharo-graphics/IconFactory](https://github.com/pharo-graphics/IconFactory)
- [pharo-graphics/Panel](https://github.com/pharo-graphics/Panel)
- [pharo-graphics/pharo-sdl-experiments](https://github.com/pharo-graphics/pharo-sdl-experiments)
- [pharo-graphics/Rainbows](https://github.com/pharo-graphics/Rainbows)
- [pharo-graphics/RoassalDocumentation](https://github.com/pharo-graphics/RoassalDocumentation)
- [pharo-graphics/Spec-Brick](https://github.com/pharo-graphics/Spec-Brick)
- [pharo-graphics/Tutorials](https://github.com/pharo-graphics/Tutorials)
- [pharo-llm/pharo-agent](https://github.com/pharo-llm/pharo-agent)
- [pharo-llm/pharo-bench-tester](https://github.com/pharo-llm/pharo-bench-tester)
- [pharo-llm/pharo-bot](https://github.com/pharo-llm/pharo-bot)
- [pharo-llm/pharo-cloud](https://github.com/pharo-llm/pharo-cloud)
- [pharo-llm/pharo-copilot](https://github.com/pharo-llm/pharo-copilot)
- [pharo-llm/pharo-huggingface](https://github.com/pharo-llm/pharo-huggingface)
- [pharo-llm/pharo-llm](https://github.com/pharo-llm/pharo-llm)
- [pharo-llm/pharo-llm-icon](https://github.com/pharo-llm/pharo-llm-icon)
- [pharo-llm/pharo-tree-sitter](https://github.com/pharo-llm/pharo-tree-sitter)
- [pharo-nosql/PersistenceQuery](https://github.com/pharo-nosql/PersistenceQuery)
- [pharo-nosql/pharo-ejdb](https://github.com/pharo-nosql/pharo-ejdb)
- [pharo-pkg/pakbot](https://github.com/pharo-pkg/pakbot)
- [pharo-pkg/pharo-counter-ui](https://github.com/pharo-pkg/pharo-counter-ui)
- [pharo-pkg/project-repository](https://github.com/pharo-pkg/project-repository)
- [pharo-project/10Years](https://github.com/pharo-project/10Years)
- [pharo-project/aleph](https://github.com/pharo-project/aleph)
- [pharo-project/app-deployer](https://github.com/pharo-project/app-deployer)
- [pharo-project/app-images](https://github.com/pharo-project/app-images)
- [pharo-project/BetterFormatter](https://github.com/pharo-project/BetterFormatter)
- [pharo-project/homebrew-pharo](https://github.com/pharo-project/homebrew-pharo)
- [pharo-project/largeImages](https://github.com/pharo-project/largeImages)
- [pharo-project/newsletter](https://github.com/pharo-project/newsletter)
- [pharo-project/OldCompiler](https://github.com/pharo-project/OldCompiler)
- [pharo-project/pharo-archlinux](https://github.com/pharo-project/pharo-archlinux)
- [pharo-project/pharo-benchmarks](https://github.com/pharo-project/pharo-benchmarks)
- [pharo-project/pharo-bounties](https://github.com/pharo-project/pharo-bounties)
- [pharo-project/pharo-build-scripts](https://github.com/pharo-project/pharo-build-scripts)
- [pharo-project/pharo-changelogs](https://github.com/pharo-project/pharo-changelogs)
- [pharo-project/pharo-ci](https://github.com/pharo-project/pharo-ci)
- [pharo-project/pharo-core](https://github.com/pharo-project/pharo-core)
- [pharo-project/pharo-deployment-scripts](https://github.com/pharo-project/pharo-deployment-scripts)
- [pharo-project/pharo-docker](https://github.com/pharo-project/pharo-docker)
- [pharo-project/pharo-flyers](https://github.com/pharo-project/pharo-flyers)
- [pharo-project/pharo-gsoc](https://github.com/pharo-project/pharo-gsoc)
- [pharo-project/pharo-llvmDisassembler](https://github.com/pharo-project/pharo-llvmDisassembler)
- [pharo-project/pharo-minimal-scripts](https://github.com/pharo-project/pharo-minimal-scripts)
- [pharo-project/pharo-openbuildservice](https://github.com/pharo-project/pharo-openbuildservice)
- [pharo-project/pharo-potentialEnhancementLogs](https://github.com/pharo-project/pharo-potentialEnhancementLogs)
- [pharo-project/pharo-project-consultants](https://github.com/pharo-project/pharo-project-consultants)
- [pharo-project/pharo-project-contributors](https://github.com/pharo-project/pharo-project-contributors)
- [pharo-project/pharo-regression-testing](https://github.com/pharo-project/pharo-regression-testing)
- [pharo-project/pharo-setup-gha](https://github.com/pharo-project/pharo-setup-gha)
- [pharo-project/pharo-StarterKitScripts](https://github.com/pharo-project/pharo-StarterKitScripts)
- [pharo-project/pharo-ubuntu](https://github.com/pharo-project/pharo-ubuntu)
- [pharo-project/pharo-unicorn](https://github.com/pharo-project/pharo-unicorn)
- [pharo-project/pharo-update](https://github.com/pharo-project/pharo-update)
- [pharo-project/pharo-vm-tunning](https://github.com/pharo-project/pharo-vm-tunning)
- [pharo-project/pharo-website](https://github.com/pharo-project/pharo-website)
- [pharo-project/pharo-weekly](https://github.com/pharo-project/pharo-weekly)
- [pharo-project/pharo-zeroconf](https://github.com/pharo-project/pharo-zeroconf)
- [pharo-project/pharo5-vm](https://github.com/pharo-project/pharo5-vm)
- [pharo-project/PharoCommKit](https://github.com/pharo-project/PharoCommKit)
- [pharo-project/pharodays](https://github.com/pharo-project/pharodays)
- [pharo-project/PharoEnhancementProposals](https://github.com/pharo-project/PharoEnhancementProposals)
- [pharo-project/PharoMap](https://github.com/pharo-project/PharoMap)
- [pharo-project/PharoTalks](https://github.com/pharo-project/PharoTalks)
- [pharo-project/PharoWeb20](https://github.com/pharo-project/PharoWeb20)
- [pharo-project/pheps](https://github.com/pharo-project/pheps)
- [pharo-project/reEngine](https://github.com/pharo-project/reEngine)
- [pharo-project/Topic-Rules](https://github.com/pharo-project/Topic-Rules)
- [pharo-project/Topics-TestAnalyzer](https://github.com/pharo-project/Topics-TestAnalyzer)
- [pharo-pulsar/pulsar-installers](https://github.com/pharo-pulsar/pulsar-installers)
- [pharo-pulsar/pulsar-remote-rpc](https://github.com/pharo-pulsar/pulsar-remote-rpc)
- [pharo-rdbms/garage](https://github.com/pharo-rdbms/garage)
- [pharo-rdbms/glorp-garage](https://github.com/pharo-rdbms/glorp-garage)
- [pharo-rdbms/glorp-sqlite3](https://github.com/pharo-rdbms/glorp-sqlite3)
- [pharo-rdbms/Pharo-ODBC](https://github.com/pharo-rdbms/Pharo-ODBC)
- [pharo-spec/eyeinspector](https://github.com/pharo-spec/eyeinspector)
- [pharo-spec/gtk-bindings](https://github.com/pharo-spec/gtk-bindings)
- [pharo-spec/gtk-bundle-builder](https://github.com/pharo-spec/gtk-bundle-builder)
- [pharo-spec/icetray](https://github.com/pharo-spec/icetray)
- [pharo-spec/mars-gtk](https://github.com/pharo-spec/mars-gtk)
- [pharo-spec/NewTools-DocumentationReader](https://github.com/pharo-spec/NewTools-DocumentationReader)
- [pharo-spec/NewTools-ProcessBrowser](https://github.com/pharo-spec/NewTools-ProcessBrowser)
- [pharo-spec/phonebook-example](https://github.com/pharo-spec/phonebook-example)
- [pharo-spec/smalltodo-example](https://github.com/pharo-spec/smalltodo-example)
- [pharo-spec/Spec-Form](https://github.com/pharo-spec/Spec-Form)
- [pharo-spec/Spec-Gtk](https://github.com/pharo-spec/Spec-Gtk)
- [pharo-spec/Spec-QA](https://github.com/pharo-spec/Spec-QA)
- [pharo-spec/spec-tuto](https://github.com/pharo-spec/spec-tuto)
- [pharo-vcs/Rita](https://github.com/pharo-vcs/Rita)
- [pharo-vcs/test-project-tonel-no-master](https://github.com/pharo-vcs/test-project-tonel-no-master)
- [pharo-vcs/test-project-with-dep](https://github.com/pharo-vcs/test-project-with-dep)
- [pharo/MustBeBooleanMagic](https://github.com/pharo/MustBeBooleanMagic)
- [pillar-markup/Booklet-ForTests](https://github.com/pillar-markup/Booklet-ForTests)
- [pillar-markup/BookTester](https://github.com/pillar-markup/BookTester)
- [pillar-markup/FoliageSample](https://github.com/pillar-markup/FoliageSample)
- [pillar-markup/GitHubMarkdown](https://github.com/pillar-markup/GitHubMarkdown)
- [pillar-markup/Microdown-Agenda](https://github.com/pillar-markup/Microdown-Agenda)
- [pillar-markup/MicrodownTestBed](https://github.com/pillar-markup/MicrodownTestBed)
- [pillar-markup/MicroEd](https://github.com/pillar-markup/MicroEd)
- [pillar-markup/Pillar-Archetype](https://github.com/pillar-markup/Pillar-Archetype)
- [pillar-markup/PillarFoundation](https://github.com/pillar-markup/PillarFoundation)
- [pillar-markup/Presentations](https://github.com/pillar-markup/Presentations)
- [pillar-markup/ToDebugConversionPharoByExample9](https://github.com/pillar-markup/ToDebugConversionPharoByExample9)
- [pillar-markup/ToDebugConversionPharoWithStyle](https://github.com/pillar-markup/ToDebugConversionPharoWithStyle)
- [pillar-markup/ToDebugMathSupport](https://github.com/pillar-markup/ToDebugMathSupport)
- [SeasideSt/Parasol](https://github.com/SeasideSt/Parasol)
- [SeasideSt/PharoWithStyle](https://github.com/SeasideSt/PharoWithStyle)
- [SeasideSt/Seaside-Legacy30](https://github.com/SeasideSt/Seaside-Legacy30)
- [SeasideSt/Seaside-website](https://github.com/SeasideSt/Seaside-website)
- [SeasideSt/SeasideDynamicSVG](https://github.com/SeasideSt/SeasideDynamicSVG)
