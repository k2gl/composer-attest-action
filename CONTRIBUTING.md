# Contributing

Run `make verify` before opening a pull request. The action's shell scripts must
pass ShellCheck and the archive and attestation regression tests. Set up the
dependencies described in [development and release verification](docs/development.md).

Keep workflow permissions scoped to the job that needs them. Use environment
variables for values supplied by callers, and keep existing release tags stable.
Add tests for changed archive or verification behavior.

For security reports, follow [SECURITY.md](SECURITY.md).
