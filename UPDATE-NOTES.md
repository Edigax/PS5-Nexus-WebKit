# WebKit 1.0.2 dependency maintenance

Upload these changed files into matching repository paths. No UI, assets,
exploit implementation, or runtime payload-loading code is changed.

Prerequisite: publish PS5 Nexus Loader 1.0.1 first, including its ELF and
sha256sums.txt. Then use Actions > Release PS5-Nexus-WebKit > Run workflow
on main with no custom tag. This source update does not change an already
installed console tile until you install the newly built WebKit release.

Pins elfldr v0.28-8e1af35 and Nexus Loader ps5-nexus-loader-v1.0.1.
Requires a published GitHub SHA-256 digest or sha256sums.txt entry.
Rejects mismatched tags, ambiguous assets, missing checksums and corrupt files.
Removes unchecked offline fallback and stale latest-cache reuse. Build-time
internet is now required for verification, even for cached dependencies.
Installed offline operation is unchanged. Published hashes establish agreement
with the release, not independent author identity or payload safety.
GitHub API credentials are not attached to release asset requests.
Version bumped from supplied 1.0.1 to 1.0.2; do not reuse an existing release tag.

Local validation: seven mocked downloader tests and Bash syntax passed.
No live downloads, SDK build, release publication, or PS5 test performed.
Existing WebKit build/tests must pass in Actions before using the new installer.
