# Development and release verification

On Linux, install Git, Bash, GNU coreutils, tar, jq, Make, ShellCheck and GitHub
CLI. Authenticate with `gh auth login` to access the public release fixtures.

```sh
make verify
```

The tests create an isolated checkout, exercise archive naming and contents,
and reject unsafe caller inputs. The portable bundle test downloads a known
release artifact, checks its SHA-256 and verifies its authenticated source ref
and commit. Mismatched refs, commits and modified artifacts must fail.
No test uploads a release asset.

For an optional local hook, install pre-commit and run `pre-commit install`.
It runs ShellCheck on staged shell scripts.

## CI and release

Trusted pushes execute the composite action using GitHub's OIDC identity and
verify the attested archive and dist zipball. The job also downloads and verifies
the portable bundle. Pull requests run the local verification gate without
release privileges.

After green CI on main, a new version tag starts the release job, which
attaches the original archive and both portable attestation formats to the
GitHub release. Verify the published archive with its attached bundle and the
expected tag and commit before recommending the new version to callers.

Pin the action by the commit SHA of the verified release in workflows that
require immutable dependencies.
