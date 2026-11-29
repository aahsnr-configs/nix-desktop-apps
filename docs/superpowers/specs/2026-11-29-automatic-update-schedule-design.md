# Automatic Update Schedule

## Intent
Improve the reliability of the repository's existing scheduled package updates without changing their review-before-merge behavior.

## Goals and non-goals
- Move the daily GitHub Actions schedule from 08:00 to 08:17 UTC.
- Keep manual dispatch, four independent updater jobs, validation/build checks, and per-package pull requests unchanged.
- Do not auto-merge updates or change repository-level GitHub settings.

## Approaches
- Keep 08:00 unchanged: smallest diff, but GitHub documents possible delays or dropped schedules during peak load, especially at the start of an hour.
- Shift to 08:17 UTC (selected): one-line change that avoids the top of the hour while preserving current behavior.
- Auto-merge update PRs: excluded because the request is to set up automatic updates, not bypass review.

## Constraints and remaining checks
Scheduled workflows run only when the workflow exists on the default branch. Repository Actions enablement and permission to create PRs are external settings and cannot be verified from this checkout.
