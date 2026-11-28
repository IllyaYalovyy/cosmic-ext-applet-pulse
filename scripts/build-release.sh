#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
repo=$(pwd)
for tool in cargo rustc python3 git tar gzip sha256sum rpmbuild rpm; do
    command -v "$tool" >/dev/null || { printf 'Missing build tool: %s\n' "$tool" >&2; exit 1; }
done
# Release assets must correspond to the committed source archive.
if ! git diff --quiet || ! git diff --cached --quiet; then
    printf 'Commit the release changes before building artifacts.\n' >&2
    exit 1
fi
./scripts/check-version.py
./scripts/quality.sh
# CI snapshots sort below the stable RPM (Release: 1) for the same version.
rpm_release=${PULSE_RPM_RELEASE:-1}
[[ "$rpm_release" =~ ^[0-9]+([.][A-Za-z0-9]+)*$ ]] || { printf 'Invalid RPM release\n' >&2; exit 1; }
version=$(python3 -c 'import tomllib; print(tomllib.load(open("Cargo.toml", "rb"))["package"]["version"])')
name=cosmic-ext-applet-pulse
host=$(rustc -vV | sed -n 's/^host: //p')
arch=$(rpm --eval '%{_target_cpu}')
case "$host" in
    x86_64-unknown-linux-gnu|aarch64-unknown-linux-gnu) ;;
    *) printf 'Unsupported release host: %s\n' "$host" >&2; exit 1 ;;
esac
export SOURCE_DATE_EPOCH
SOURCE_DATE_EPOCH=$(git show -s --format=%ct HEAD)
output="$repo/dist/$version"
work=$(mktemp -d "$repo/target/release-package.XXXXXX")
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$output" "$work/rpm/"{BUILD,BUILDROOT,RPMS,SOURCES,SPECS,SRPMS,tmp}
cargo metadata --locked --format-version 1 --filter-platform "$host" > "$work/metadata.json"
license_expression=$(python3 scripts/bundle-dependencies.py "$work/metadata.json" "$work/dependency-sources" "$work/third-party-licenses")
sources="$work/rpm/SOURCES"
git archive --format=tar --prefix="$name-$version/" HEAD | gzip -n > "$sources/$name-$version-source.tar.gz"
tar --sort=name --mtime="@$SOURCE_DATE_EPOCH" --owner=0 --group=0 --numeric-owner -C "$work" -czf "$sources/third-party-licenses.tar.gz" third-party-licenses
python3 - "$version" "$license_expression" "$rpm_release" "$work/rpm/SPECS/pulse.spec" <<'SPEC'
from pathlib import Path
import sys
version, licenses, release, dest = sys.argv[1:]
template = Path("packaging/pulse.spec.in").read_text()
Path(dest).write_text(template.replace("@VERSION@", version).replace("@LICENSE@", licenses).replace("@RPM_RELEASE@", release))
SPEC
rpm_args=(--define "_topdir $work/rpm" --define "_tmppath $work/rpm/tmp")
if [[ -n ${CARGO_BUILD_JOBS:-} ]]; then
    rpm_args+=(--define "_smp_build_ncpus $CARGO_BUILD_JOBS")
fi
rpmbuild "${rpm_args[@]}" -bs "$work/rpm/SPECS/pulse.spec"
srpms=("$work/rpm/SRPMS/"*.src.rpm)
mkdir -p "$repo/target/srpm/$version"
cp "${srpms[0]}" "$repo/target/srpm/$version/"
cp "$sources/$name-$version-source.tar.gz" "$output/"
CARGO_TARGET_DIR=$(realpath -m "${CARGO_TARGET_DIR:-target}") rpmbuild "${rpm_args[@]}" --rebuild "${srpms[0]}"
cp "$work/rpm/RPMS/$arch/"*.rpm "$output/"
tar --sort=name --mtime="@$SOURCE_DATE_EPOCH" --owner=0 --group=0 --numeric-owner -C "$work" -czf "$output/$name-$version-dependency-sources.tar.gz" dependency-sources
(
    cd "$output"
    sha256sum ./*.rpm ./*.tar.gz > SHA256SUMS
    sha256sum --check SHA256SUMS
)
printf 'Release artifacts: %s\n' "$output"
