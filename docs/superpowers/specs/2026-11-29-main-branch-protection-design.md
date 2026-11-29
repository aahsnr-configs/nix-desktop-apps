# Main Branch Protection

## Intent
Protect `main` while keeping scheduled package updates as reviewable pull requests.

## Selected approach
Use GitHub branch protection via `gh` to require pull requests and the existing CI check `check`. Apply rules to administrators too, block force-pushes and deletion, and require zero formal approvals so a solo maintainer is not blocked. Keep manual review; do not enable auto-merge.

## Alternatives
- Require one approving review: stronger enforcement, but a second maintainer would be needed to merge.
- Require CI only: permits direct pushes, so it does not protect the branch from unreviewed changes.

## Impact and constraints
The local commit `2ebc81e` cannot be pushed directly to protected `main`. Put it on a topic branch and submit it as a pull request after protection is enabled. Do not merge it or change other repository settings.
