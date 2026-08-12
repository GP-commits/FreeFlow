# Contributing to FreeFlow

Thank you for improving FreeFlow. Bug reports, documentation fixes, accessibility improvements, and focused code changes are welcome.

## Before you begin

- Search existing issues before opening a new one.
- Use GitHub Discussions for setup questions and broad ideas.
- For security issues, follow [SECURITY.md](SECURITY.md) instead of opening a public issue.
- Keep proposals aligned with FreeFlow's local-first, privacy-preserving scope.

## Development setup

FreeFlow targets Fedora KDE. Clone your fork and create a branch from `main`:

```bash
git clone https://github.com/YOUR-USERNAME/FreeFlow.git
cd FreeFlow
git switch -c fix/short-description
```

Run the checks before submitting a pull request:

```bash
python3 -m unittest discover -s tests -v
bash -n bin/freeflow install-fedora.sh setup-paste.sh uninstall.sh
```

If ShellCheck is installed, also run:

```bash
shellcheck bin/freeflow install-fedora.sh setup-paste.sh uninstall.sh
```

## Pull requests

- Make one coherent change per pull request.
- Explain the problem, the approach, and how you tested it.
- Add or update tests for behavior changes.
- Update the README and changelog when user-facing behavior changes.
- Avoid adding network services, telemetry, or cloud dependencies without prior discussion.
- Confirm that your contribution is licensed under the MIT License.

Maintainers may request changes or close proposals that conflict with the project's scope. Reviews should be technical, respectful, and actionable.
