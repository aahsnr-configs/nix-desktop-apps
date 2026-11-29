# Automatic Update Schedule Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Move the daily automatic update schedule to 08:17 UTC.

**Architecture:** Change only the existing GitHub Actions cron expression. Preserve manual dispatch, package update jobs, validation/builds, and reviewable pull requests.

**Tech Stack:** GitHub Actions workflow YAML.

**Spec:** `docs/superpowers/specs/2026-11-29-automatic-update-schedule-design.md`

## Global Constraints

- Keep the daily schedule and manual dispatch.
- Keep package updates as pull requests; do not auto-merge.
- Do not change repository-level GitHub settings.

## Review Focus

- Confirm the workflow still triggers daily at 08:17 UTC and retains `workflow_dispatch`.
- Confirm the four updater jobs and PR creation permissions remain unchanged.
- The repository's default branch and Actions settings are external and cannot be verified from this checkout.

---

### Task 1: Shift scheduled update time

**Files:**
- Modify: `.github/workflows/update.yml:5`

- [ ] Change the cron expression from `"0 8 * * *"` to `"17 8 * * *"`.
- [ ] Run `actionlint .github/workflows/update.yml` if `actionlint` is installed; otherwise inspect the resulting diff and run `git diff --check`.
- [ ] Confirm manual dispatch and all four updater jobs remain unchanged.
