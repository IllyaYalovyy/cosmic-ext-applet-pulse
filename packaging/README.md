# Fedora packages

GitHub Actions builds a source RPM on each push and pull request, rebuilds it on Fedora 45 x86_64, and tests the resulting binary. Successful pushes to main also publish a GitHub prerelease named after the commit.

## Copr releases

A stable tag such as `v0.5.2` must match the version in Cargo.toml. Pushing the tag runs all checks on that commit, submits the tested source RPM to [the Pulse Copr project](https://copr.fedorainfracloud.org/coprs/etf2026/cosmic-ext-applet-pulse/), and waits for Copr to finish. A fresh Fedora container then installs that version with DNF and runs a sensor sample. After that test passes, GitHub publishes a stable release with the binary and source RPMs, source archives, test artifacts and checksums. The stable release workflow can also be rerun manually with the successful tag workflow run ID.

### One-time configuration

1. In GitHub **Settings → Environments**, create `copr-release`. Under **Deployment branches and tags**, select **Selected branches and tags** and add the **Tag** pattern `v*.*.*` as the only allowed ref.
2. In that environment, create a secret named `COPR_CONFIG` containing the complete configuration from the [Copr API credentials page](https://copr.fedorainfracloud.org/api/). Use an account with build permission on `etf2026/cosmic-ext-applet-pulse`. Replace the secret when the token expires.
3. In Copr, enable the `fedora-45-x86_64` target and build network access so Cargo can fetch locked dependencies.

### Publish a version

After the release commit reaches main, tag that commit and push the tag. For example:

```sh
git tag -a v0.5.2 -m 'Pulse 0.5.2'
git push origin v0.5.2
```

A successful build makes the package available to Fedora users:

```sh
sudo dnf copr enable etf2026/cosmic-ext-applet-pulse
sudo dnf install cosmic-ext-applet-pulse
```

If the DNF verification fails after Copr succeeds, rerun the failed job in GitHub Actions. Publish packaging corrections with a new patch version.

## Build locally

On Fedora, install the compiler and development libraries listed in the [README](../README.md), plus the Fedora `rust` and `cargo` packages (1.95 or newer), `rpm-build`, Git and Python 3.11+. The quality checks also require Clippy and rustfmt.

From a clean commit, run `./scripts/build-release.sh`. The script renders the spec using the Cargo version and dependency license inventory. The source RPM contains the project source and license notices. The RPM build fetches the dependency revisions pinned in Cargo.lock, builds the executable, and runs the tests.

Find the source RPM in `target/srpm/<version>/` and the binary RPM, source archives and checksums in `dist/<version>/`. To run the additional CI checks and inspect the packaged sensor sample, run `./scripts/ci-checks.sh` followed by `./scripts/verify-release.sh`.
