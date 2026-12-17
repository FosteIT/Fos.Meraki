# Updating and releasing

Cisco publishes new versions of the Meraki Dashboard API often. Fos.Meraki follows them: build from the new descriptions, see what
changed for callers, and release with a version number that says so. Two workflows do it:

1. Every weekday morning, [`api-update.yml`](../.github/workflows/api-update.yml) downloads Cisco's newest API
   descriptions. If one changed, it builds, tests, and opens a pull request that says what changed for callers and what
   the next version is.
2. You review the pull request and merge it. Merging it releases: [`release.yml`](../.github/workflows/release.yml)
   publishes the module to the PowerShell Gallery and the client to nuget.org, and makes a GitHub release.

Nothing is merged or released without you.

## The files that record a build

| File | What |
|---|---|
| [`api-lock.json`](../api-lock.json) | Every API description the build read: its file, its API version and a hash of its content. |
| [`reference/`](../reference/) | Every cmdlet and its parameters (`<Module>.md`), the same with the clients' models and their properties for comparing (`<Module>.json`), and `coverage.md`. |
| [`CHANGELOG.md`](../CHANGELOG.md) | What changed in each version. |
| [`product.json`](../product.json) | `version`: the version the next build gets. |

Commit them with every update: the next update is compared with them.

## The update pull request

The pull request is on the `api-update` branch, labelled `api-update`, and `breaking` when something was removed or
changed type. Its title names the APIs that changed and the next version:
`Meraki API update: spec3.json 1.77.0 -> 1.78.0 (patch, 0.1.1)`. Its body lists:

- the API descriptions that changed, with their versions;
- what changed for callers, breaking first: cmdlets and their parameters, and the client's models and their properties;
- the coverage before and after, and any new operation that has no cmdlet;
- the tests: `fosrest test`, every cmdlet against a fake API.

`reference/Fos.Meraki.md` (and the other modules' pages) in the pull request's files shows each changed cmdlet's syntax before and after. Read the
breaking changes before merging: they are what breaks a script or a program.

There is one update pull request at a time. While it's open, each run makes it again from `main` with the newest
descriptions. If the build or a test failed, the pull request is a draft with the end of what failed, and the run fails,
so GitHub notifies you. Fix it on `main` (or in FosRest), and the next run updates it.

To choose another version, or add to the `CHANGELOG.md` entry, push to the branch just before you merge: they're plain
files. The next run makes the branch again from `main` and replaces your commit.

## An update by hand

The same steps, on your machine:

```powershell
./build.ps1 -Update                                       # the newest descriptions, and a build from them
./fosrest.ps1 test ./out                                   # every cmdlet against a fake API
./fosrest.ps1 specs ./product.json                         # what changed since api-lock.json, and the lock written
./fosrest.ps1 docs ./product.json                          # reference/ and the README's table
./fosrest.ps1 diff ./product.json --changelog --set-version
```

`fosrest specs` lists the descriptions added, removed or changed, with the API versions:

```
Specs: 1; 1 changed, 0 added, 0 removed since api-lock.json.
  changed api-docs/spec3.json (1.77.0 -> 1.78.0)
```

`fosrest diff` compares `reference/` and `api-lock.json` with the last commit, says what changed for callers, sets the
next version in `product.json`, and puts an entry on top of `CHANGELOG.md`. Read both before you commit: the entry
lists every removed cmdlet and parameter, which is what breaks scripts.

## Version numbers

| Change | Before 1.0.0 | From 1.0.0 |
|---|---|---|
| A cmdlet, parameter or valid value removed; a parameter's type changed; a parameter mandatory where it wasn't. A model or a model's property removed, or a property's type changed | minor: 0.1.0 → 0.2.0 | major: 1.2.0 → 2.0.0 |
| A cmdlet, parameter or valid value added; a parameter no longer mandatory. A model or a property added | patch: 0.1.0 → 0.1.1 | minor: 1.2.0 → 1.3.0 |
| Only a synopsis or a description changed | patch | patch |

A prerelease counts up its last number: `0.2.0-preview.1` → `0.2.0-preview.2`.

## Releasing

A push to `main` that changes `product.json`'s `version` releases that version; merging an update pull request is
such a push. Run the Release workflow by hand from the Actions tab to release the version in `product.json` if it isn't
released yet: that's how the first version goes out. A version with a tag is left alone.

The release:

1. downloads Cisco's descriptions again, and stops if they're no longer the ones in `api-lock.json`: what was
   reviewed is what's released (the next update pull request takes the change);
2. builds, runs `fosrest test`, and checks that `reference/` matches the build;
3. publishes the module to the PowerShell Gallery (with `FosRest.Engine` checked first), unless that version is there;
4. pushes the client package to nuget.org;
5. makes the GitHub release `v<version>` with the `CHANGELOG.md` entry, which tags the commit.

A release that failed can be run again from the Actions tab: what was published already is skipped.

Versions on the PowerShell Gallery and nuget.org can be unlisted but never deleted or replaced.

## The fosrest tool

[`.config/dotnet-tools.json`](../.config/dotnet-tools.json) pins the FosRest version builds use. After a FosRest
release, raise it, build, and run the tests and `fosrest diff`: a new generator can change cmdlets too.
