# Main Branch Protection

## Intent
Protect `main` while keeping scheduled package updates as reviewable pull requests.

## Selected approach
Use GitHub branch protection via `gh` to require pull requests and the existing CI check `check` for non-admins. Do not enforce protection for administrators: admins can bypass all rules, including PRs, CI, force-push, and deletion. Require zero formal approvals, keep manual review for PRs, and do not enable auto-merge.

## Alternatives
- Require one approving review: stronger enforcement, but a second maintainer would be needed to merge.
- Require CI only: permits direct pushes, so it does not protect the branch from unreviewed changes.

## Impact and constraints
The current `main` already contains commit `2ebc81e` and the design/plan documents. An admin may push directly; non-admin pushes remain subject to the PR and CI rules. Do not force-push or change unrelated repository settings.
