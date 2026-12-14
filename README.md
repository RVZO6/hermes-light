# Hermes Light builds

Unofficial macOS builds of **Hermes Light**, the remote-only desktop client for
[Hermes Agent](https://github.com/NousResearch/hermes-agent). Hermes Light is the
desktop app without the local runtime: it only connects to a Hermes you run
somewhere else. The full app is about 2.5 GB; Light is about 360 MB.

Nous Research's release pipeline builds only the full app, so this repository
builds Light from each stable upstream release, unmodified, with
`HERMES_DESKTOP_VARIANT=light`.

## Install

```sh
brew install --cask rvzo6/tap/hermes-light
```

Apple Silicon only. The app is ad-hoc signed, not notarized; the cask clears the
quarantine flag so it opens normally.

## How it works

`.github/workflows/build.yml` checks hourly for a new stable release of
`NousResearch/hermes-agent`. For each one it checks out that tag, runs
`scripts/build-light.sh` with the Node and pnpm versions pinned in the
upstream `pm/lock.json`, and publishes the zip and `SHA256SUMS` as a release
with the same tag. The tap's updater verifies the checksum before bumping the cask.

Build locally:

```sh
scripts/build-light.sh path/to/hermes-agent 1.0.4 dist
```

Not affiliated with Nous Research. Hermes Agent is MIT-licensed.
