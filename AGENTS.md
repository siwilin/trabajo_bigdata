# Spotify analytics agent guide

Read PROJECT.md and NEXT.md first. Adapted from data-project-agent-template
1.0.0; provenance is in TEMPLATE_ORIGIN.json. All deliverables use English.

The primary session coordinates; at most two children may be active. Before
non-trivial delegation use the prompt-reviewer contract. Give every task an
objective, input allowlist, output, edit zone, verification, stop condition and
escalation boundary. One editor per zone. No recursive delegation. Use the
statistical-reviewer for claims and delivery-review for independent closure.
Read-only reviewers propose changes, never author and approve the same patch.
Report real file:line evidence, commands and unverified assumptions.

Roles are defined in .codex/config.toml. Do not equate copied TOML, a renamed
chat or a static validator with native runtime registration. If named native
roles are unavailable, explicitly disclose contract-based delegation.

Use the signed-in model and standard service tier; no billing/key fallback.
Keep the R environment isolated with renv (this is not a Python data project).
Python is used only for the standard-library agent registry checker.

Checks: Rscript tests/test_pipeline.R; Rscript R/99_run_pipeline.R;
Rscript R/03_verify_metrics.R; quarto render; python scripts/check_agents.py.
Rendering requires a local Spotify export; synthetic tests require none.
Record fresh results in NEXT.md and review/REVIEW.md; never claim an unexecuted
Power BI desktop check passed. Run relevant checks after domain changes.

Never commit raw JSON, processed listening histories, credentials, environments,
PBIX files or logs. Aggregate report results are the authorized public portfolio.
Do not expose IP/device/account identifiers in outputs. Do not rewrite Git
history or force-push without explicit permission. Inspect staged content before
commit; push only with user authorization. Retain the local raw source.

Use the documented event grain, end-time timezone, units and missing-value
policy. Do not infer completion, intention, causality or population behaviour
from an account event log. Stop on auth/quota/permission failures and leave an
exact next action plus remaining evidence in NEXT.md.
