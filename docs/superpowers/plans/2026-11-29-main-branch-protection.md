# Main Branch Protection Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Protect the repository's `main` branch with PR and CI requirements.

**Architecture:** Configure GitHub's existing `main` branch via `gh api`; require a pull request and the existing `check` CI result, including administrators. Then publish the existing local commit through a topic branch and PR, without merging it.

**Tech Stack:** Git, GitHub CLI (`gh`), GitHub REST API.

**Spec:** `docs/superpowers/specs/2026-11-29-main-branch-protection-design.md`

## Global Constraints

- Require PRs and the existing status check `check`.
- Enforce protection for administrators; block force-pushes and branch deletion.
- Require zero formal approvals; keep PRs reviewable, with no auto-merge.
- Do not merge the pending PR or change unrelated repository settings.

## Review Focus

- Verify the protected branch has exactly the intended PR, CI, admin, force-push, and deletion rules.
- Verify `check` is the existing CI job and reports on pull requests.
- Preserve the local commit by publishing it on a topic branch; never force-push `main`.

---

### Task 1: Protect `main`

**Files:**
- Remote: `aahsnr-configs/nix-desktop-apps`, branch `main`

- [ ] Wait for the pending read-only review of commit `2ebc81e`; resolve any blocking finding before changing GitHub.
- [ ] Confirm `GET /repos/aahsnr-configs/nix-desktop-apps/branches/main/protection` still reports no existing rule.
- [ ] Use `gh api -X PUT` on that endpoint with:
  - `required_status_checks`: `strict: false`, `checks: [{context: "check"}]`
  - `required_pull_request_reviews`: `required_approving_review_count: 0`, other review requirements disabled
  - `enforce_admins: true`, `allow_force_pushes: false`, `allow_deletions: false`, `restrictions: null`
- [ ] Read the rule back with `gh api` and verify each selected value.

### Task 2: Publish the pending change through a PR

**Files:**
- Create: `docs/superpowers/specs/2026-11-29-main-branch-protection-design.md`
- Create: `docs/superpowers/plans/2026-11-29-main-branch-protection.md`
- Existing commit: `2ebc81e` (`chore: move automatic updates off the hour`)

- [ ] Check that `chore/automatic-updates-08-17` is unused, then create it at the current commit so the protected `main` is not pushed directly.
- [ ] Commit the two protection documents on that topic branch.
- [ ] Push `chore/automatic-updates-08-17` without force and create a PR against `main` titled `chore: schedule automatic updates at 08:17 UTC`.
- [ ] Confirm the PR receives the `check` CI result; leave it open and do not merge.
