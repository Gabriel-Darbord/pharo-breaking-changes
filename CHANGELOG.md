# Changelog

## Unreleased

### Added

- Compare two versions of a Pharo project, each loaded in an image of its own.
- Prove each certain break with code that works with the old version and fails with
  the new one.
- Run the old tests with the new code, and tell the changes of behaviour.
- Rules that say what is public, and a file with which a project corrects them.
- The smallest honest version number, a report, a JSON answer, and drafts of a
  changelog entry, of a page for users and of a script that changes their code.
- The command `breaking-changes ready`: whether the new version selection of Metacello
  resolves a project, which line of which baseline is the cause, and what repairs it.
  With `--catalog`, it does so for a list of projects, and ranks the repairs. The
  answer for the projects of pharo-catalog is in `docs/ready-projects.md`.
- The command `breaking-changes`, a workflow for GitHub Actions, and pages in the
  inspector.
