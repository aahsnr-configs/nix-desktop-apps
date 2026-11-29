# Main Branch Protection Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Protect the repository's `main` branch with PR and CI requirements.

**Architecture:** Configure GitHub's existing `main` branch via `gh api`; require a pull request and the existing `check` CI result for non-admins. Set `enforce_admins: false`, which lets admins bypass all rules. Publish the local Podman hash correction directly as an admin, without force-pushing.

**Tech Stack:** Git, GitHub CLI (`gh`), GitHub REST API.

**Spec:** `docs/superpowers/specs/2026-11-29-main-branch-protection-design.md`

## Global Constraints

- Require PRs and the existing status check `check`.
- Do not enforce protection for administrators; admins may bypass all rules. Block force-pushes and branch deletion for non-admins.
- Require zero formal approvals; keep PRs reviewable, with no auto-merge.
- Do not use auto-merge or change unrelated repository settings.

## Review Focus

- Verify the protected branch has exactly the intended PR, CI, admin-bypass, force-push, and deletion rules.
- Verify `check` is the existing CI job and reports on pull requests.
- Preserve the local commit and publish the Podman hash fix as an admin; never force-push `main`.

---

### Task 1: Protect `main`

**Files:**
- Remote: `aahsnr-configs/nix-desktop-apps`, branch `main`

- [ ] Wait for the pending read-only review of commit `2ebc81e`; resolve any blocking finding before changing GitHub.
- [ ] Confirm `GET /repos/aahsnr-configs/nix-desktop-apps/branches/main/protection` still reports no existing rule.
- [ ] Use `gh api -X PUT` on that endpoint with:
  - `required_status_checks`: `strict: false`, `checks: [{context: "check"}]`
  - `required_pull_request_reviews`: `required_approving_review_count: 0`, other review requirements disabled
  - `enforce_admins: false`, `allow_force_pushes: false`, `allow_deletions: false`, `restrictions: null`
- [ ] Read the rule back with `gh api` and verify each selected value.

### Task 2: Fix Podman Desktop hash and publish as admin

**Files:**
- Modify: `packages/podman-desktop.nix`
- Modify: `docs/superpowers/specs/2026-11-29-main-branch-protection-design.md`
- Modify: `docs/superpowers/plans/2026-11-29-main-branch-protection.md`

- [ ] Set Podman Desktop 1.31.0's fixed-output hash to the value reproduced by the failing source build.
- [ ] Verify the source derivation and full Podman Desktop package build.
- [ ] Confirm the authenticated `gh` user has admin permission, commit the hash and admin-exemption docs on `main`, and push without force; no PR is needed for an admin.
- [ ] Confirm the push receives the `check` CI result; do not use auto-merge.
