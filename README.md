# Nolvio runner

Builds and releases Nolvio on GitHub Actions. The app's source lives in a private repository; this repository holds only the release workflows, which check that source out with a read-only deploy key.

## Download

These links always give the newest build:

| Device | Download |
| --- | --- |
| Mac (Apple silicon) | [nolvio-macos-arm64.dmg](https://cdn.nolvio.dpdns.org/latest/nolvio-macos-arm64.dmg) |
| Windows | [nolvio-windows.msi](https://cdn.nolvio.dpdns.org/latest/nolvio-windows.msi) |
| Windows on ARM | [nolvio-windows-arm64.msi](https://cdn.nolvio.dpdns.org/latest/nolvio-windows-arm64.msi) |
| Linux | `curl -fsSL https://cdn.nolvio.dpdns.org/install.sh \| sh` |
| Android phone | [nolvio-phone.apk](https://cdn.nolvio.dpdns.org/latest/nolvio-phone.apk) |
| Android TV | [nolvio-tv.apk](https://cdn.nolvio.dpdns.org/latest/nolvio-tv.apk) |

Every version is also under [Releases](../../releases).

## Releasing

Run the **Nolvio release** workflow by hand (Actions → Nolvio release → Run workflow). It builds every platform whose source changed since its last published build; `force` rebuilds them anyway. Only the repository owner can start it, and pull requests never run it.
