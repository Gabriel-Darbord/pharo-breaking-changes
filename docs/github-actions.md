# In GitHub Actions

The repository has a workflow that yours can call:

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

It compares the last tag before the commit with the files of the commit. It only
passes or fails. The report is on the page of the run. It writes no comment, and
it needs no permission to write.

| Input | Default | Meaning |
| --- | --- | --- |
| `allow` | `minor` | The level that passes: `patch`, `minor` or `major`. |
| `next` | | A version number, instead of `allow`. |
| `old` | the last tag | The old version. |
| `new` | the files of the commit | The new version. |
| `project` | the root | The folder of the project in your repository. |
| `pharo` | `13` | One version of Pharo. Call the workflow with a matrix to use several. |
| `groups` | | The groups to load, such as `Core,Tests`. |
| `tool` | `main` | The version of this tool. Give a commit to keep it the same. |

With `allow: minor`, a pull request that breaks something fails, although it can
be what you want. Then use `allow: major` in that pull request, or do not make the
check a required one.

`allow: major` never fails because of a break. It fails only when the comparison
cannot be done.

## Without the workflow

Any other server can run the command and use its [exit
status](command-line.md#the-exit-status). The checkout needs the whole history of
Git with its tags. In GitHub Actions, this is `fetch-depth: 0`.
