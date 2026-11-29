# Automatic merging for updater pull requests

## Intent

Automatically merge package-update pull requests after the existing required `check` succeeds. This is hands-off: the updater PRs will not wait for human approval.

## Current state

The updater workflow creates PRs with `GITHUB_TOKEN`; the CI workflow supports `workflow_dispatch`. Main requires a PR and the `check` status, with zero approvals. Repository auto-merge is disabled.

## Chosen approach

Use the existing CI workflow rather than adding a long-lived token:

1. Enable GitHub repository auto-merge.
2. After each updater job creates or updates a PR, dispatch CI against that PR's automation branch.
3. Queue that updater PR for auto-merge. GitHub merges only after the required `check` succeeds.

Grant the updater workflow `actions: write` to dispatch CI; retain its existing contents and pull-request permissions. If no PR exists, skip dispatch and merge. Only the four updater jobs queue PRs automatically; other PRs are unaffected by workflow behavior.

## Alternatives

- **Selected:** Dispatch existing CI using `GITHUB_TOKEN`. Avoids creating and maintaining a PAT or GitHub App secret, but checks the PR branch head rather than a synthetic merge commit.
- **Not selected:** Create PRs with a GitHub App token so normal `pull_request` CI runs. This uses the normal PR event path but requires additional credential setup and maintenance.

## Constraints and risks

- Keep the existing required `check`, PR requirement, zero-approval policy, and admin bypass; do not bypass branch protection.
- `strict: false` remains unchanged, so a PR may merge after its check passes even if `main` moved afterward.
- Confirm on the first updater PR that the dispatched `check` attaches to the PR head and auto-merge completes; no updater workflow run has demonstrated this path yet.
- Do not stage or change the existing local edit to `scripts/update-packages.sh`.
- Do not integrate this flake into `nix-dots`.

## Commit/push

Commit the design document separately from the workflow implementation. Stage only the intended files; preserve unrelated working-tree changes. Push after both commits are verified.
