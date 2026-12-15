# Hermes Light builds

Unofficial macOS builds of [Hermes Agent](https://github.com/NousResearch/hermes-agent), without the local agent runtime and tooling.

### Why?
For some reason, Nous does not build nor release the "light" builds of Hermes, despite having a build configuration for it with `HERMES_DESKTOP_VARIANT=light`. The local agent runtime takes a non-negligible amount of disk, around ~2GB, which is not desirable for those who use Hermes on a remote machine.

### Install (macOS arm64 only)

```sh
brew install --cask rvzo6/tap/hermes-light
```

>[!NOTE]
> This is ad-hoc signed, for obvious reasons

Build locally:

```sh
scripts/build-light.sh path/to/hermes-agent 1.0.4 dist
```
