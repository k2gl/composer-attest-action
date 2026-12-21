# Attest Composer Package

A GitHub Action that signs your Composer package with **GitHub build-provenance
attestations** — both the release tarball and, crucially, the **dist zipball
Composer actually installs**. It's the publish-side counterpart to
[`k2gl/composer-attest`](https://github.com/k2gl/composer-attest), the plugin that
verifies these attestations when someone runs `composer install`.

Attesting only the release tarball (what most setups do) isn't enough: Composer
downloads the GitHub *zipball*, a different artifact. This Action attests that
exact zipball, so downstream consumers can verify the package they really install.

## Usage

Add a release workflow triggered on version tags:

```yaml
name: Attest

on:
  push:
    tags: ['[0-9]*.[0-9]*.[0-9]*']

permissions:
  id-token: write        # request the Sigstore signing certificate
  attestations: write    # record the attestation
  contents: write        # attach signed assets to the release

jobs:
  attest:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - uses: k2gl/composer-attest-action@v1.1.1
```

That's it. On every version tag the Action builds and attests the tarball, fetches
and attests the Composer dist zipball, and attaches the signed tarball plus two
offline attestation bundle formats to the GitHub release:

- `.sigstore.jsonl` — the original attestations downloaded from GitHub.
- `.sigstore.json` — a Sigstore bundle verified against the release artifact,
  source repository, ref and commit, suitable for single-bundle verifiers.

## Inputs

| Input | Default | Description |
|-------|---------|-------------|
| `package-name` | repository name | Prefix for the release tarball. |
| `tag` | triggering ref | The release tag being attested. |
| `upload-to-release` | `true` | Attach the signed tarball + offline bundle to the release. |
| `github-token` | `github.token` | Token for the zipball fetch and release upload. |

Use filename-safe package names and version tags containing ASCII letters,
digits, dots, underscores, plus signs or hyphens. A leading hyphen is rejected.
For example, `my-package` and `v1.2.3-rc.1+build` are supported.

## Permissions

The calling workflow must grant:

- `id-token: write` — to obtain the Sigstore signing certificate via OIDC,
- `attestations: write` — to record the attestation,
- `contents: write` — only if `upload-to-release` is `true`.

## Verifying

Anyone can verify a package this Action signed:

```bash
# with the GitHub CLI, against the installed dist
gh attestation verify <artifact> --repo <owner>/<repo>
```

To verify the downloaded release tarball using its attached bundle:

```bash
gh attestation verify <artifact> --bundle <artifact>.sigstore.json --repo <owner>/<repo>
```

Or automatically at install time, by adding
[`k2gl/composer-attest`](https://github.com/k2gl/composer-attest) to the project —
it checks the zipball's provenance as Composer downloads it.

## How it works

On a version tag (`github.sha` dereferences to the commit — the same reference
Packagist records as the dist), the Action:

1. builds the release tarball (`git archive`) and attests it;
2. fetches `api.github.com/repos/{owner}/{repo}/zipball/{commit}` — byte-for-byte
   what Composer installs — and attests that;
3. optionally attaches the signed tarball and both offline bundle formats to the release.

Both attestations are recorded in the public Sigstore transparency log and bound
to your repository's GitHub Actions identity.

## Development

On Linux, with Git, Bash, GNU coreutils, tar, jq, Make, ShellCheck and an authenticated
GitHub CLI installed, run:

```sh
make verify
```

The checks build a test archive, reject unsafe input names, verify a pinned
published fixture and reject a modified artifact and mismatched source
references. CI additionally runs the composite action on trusted pushes
and verifies the resulting tarball and zipball against the current commit.
See [development and release verification](docs/development.md) for the full procedure.

## License

MIT
