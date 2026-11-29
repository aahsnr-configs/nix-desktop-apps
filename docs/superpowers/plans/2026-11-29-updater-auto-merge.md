# Updater PR Auto-Merge Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Automatically merge updater-created PRs after the required `check` passes.

**Architecture:** Enable GitHub auto-merge, then update each updater job to dispatch the existing CI workflow on its PR branch and queue that PR for squash auto-merge. Keep using `GITHUB_TOKEN`; do not add a long-lived secret.

**Tech Stack:** GitHub Actions YAML, `peter-evans/create-pull-request@v8.1.3`, GitHub CLI/API.

**Spec:** `docs/superpowers/specs/2026-11-29-updater-auto-merge-design.md`

## Global Constraints

- Preserve branch protection: required PR and `check`, zero approvals, `strict:false`, and `enforce_admins:false`.
- Dispatch CI on the updater PR branch before queuing auto-merge; never bypass the required `check`.
- Add only `actions:write` to the updater workflow; keep `contents:write` and `pull-requests:write`.
- Use the existing `GITHUB_TOKEN`; add no secret.
- Do not modify `scripts/update-packages.sh`, `nix-dots`, or unrelated files.
- Stage and commit the design/plan docs separately from the workflow implementation; push normally after verification.
- Do not manually dispatch the updater workflow during implementation; it could create and auto-merge real package updates.

## Review Focus

- **No diff / no PR output:** skip CI dispatch and auto-merge; verify the conditional guards use the PR number output.
- **Closed PR output:** do not dispatch CI or queue a closed PR.
- **Wrong branch ref:** each CI dispatch must use its matching `automation/*-updates` branch.
- **Dispatch failure:** the job must fail before the auto-merge step; never queue without requesting the required check.
- **Check pending or failing:** GitHub auto-merge must remain queued and must not bypass the required check.
- **New commits while checks run:** dispatch against the updated PR head and let GitHub wait for its required check.

---

### Task 1: Commit the approved design and plan separately

**Files:**
- Create: `docs/superpowers/specs/2026-11-29-updater-auto-merge-design.md`
- Create: `docs/superpowers/plans/2026-11-29-updater-auto-merge.md`

- [ ] Review both documents and run `git diff --check`.
- [ ] Stage only the two design/plan files; confirm `scripts/update-packages.sh` is not staged.
- [ ] Commit with `docs: plan updater auto-merge`.

### Task 2: Enable repository auto-merge

**Files:** GitHub repository setting only; no tracked file.

- [ ] Set `allow_auto_merge` to `true` for `aahsnr-configs/nix-desktop-apps` using `gh api`.
- [ ] Read the setting back and confirm it is `true`; confirm branch protection still requires `check` and exempts admins.

### Task 3: Dispatch CI and queue updater PRs

**Files:**
- Modify: `.github/workflows/update.yml`

- [ ] Add `actions: write` to the workflow permissions.
- [ ] Give each `create-pull-request` step `id: create_pr`; only continue when `steps.create_pr.outputs.pull-request-number` is non-empty and `steps.create_pr.outputs.pull-request-operation` is not `closed`.
- [ ] Dispatch `.github/workflows/ci.yml` with `GH_TOKEN: ${{ github.token }}` and `gh workflow run ci.yml --ref <matching automation branch>`.
- [ ] After the dispatch request succeeds, queue `steps.create_pr.outputs.pull-request-number` with `GH_TOKEN: ${{ github.token }}` and `gh pr merge <number> --auto --squash`. A failed dispatch must prevent queueing.
- [ ] Run `actionlint .github/workflows/update.yml` and `git diff --check`; confirm the existing `scripts/update-packages.sh` diff remains untouched and unstaged.
- [ ] Stage only `.github/workflows/update.yml`; inspect the staged diff and commit separately with `ci: auto-merge passing updater PRs`.
- [ ] Push both commits normally to `origin/main`; verify local and remote HEAD match and read back `allow_auto_merge:true`.
- [ ] Do not trigger the updater workflow manually. On its next scheduled run, verify a bot PR receives the required `check` and auto-merges only after it passes.
