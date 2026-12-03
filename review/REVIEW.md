# Project review — 2026-12-03

Baseline: 8e788473331cda6c9771f36b507056fef744ef6c. Scope: existing working-tree
portfolio changes, agent-template adaptation, correctness and GitHub delivery.

## Agent workflow

Template: data-project-agent-template 1.0.0, compatible files copied with hashes
in TEMPLATE_ORIGIN.json. Project-specific AGENTS.md, PROJECT.md and NEXT.md
replace generic placeholders; R dependencies stay in renv.

Prompt-reviewer requested tighter file allowlists, read-only commands and
publication boundaries; these were applied to subsequent assignments.
Statistical-reviewer independently identified the findings below. Parent
authored corrections. Delegation used explicit role contracts: this host's
spawn interface does not expose a named agent_type. Static catalogue validation
is not proof of native role loading. No model override, API key or billing
change was made. At most two children were active; finished children were closed.

## Findings and disposition

| Finding | Correction / disposition |
|---|---|
| Unknown skipped/offline flags became FALSE | Preserve NA; report true/known shares and unknown counts; synthetic test |
| URI + metadata split track identities; blanks counted inconsistently | Shared URI-first track_key with collision-resistant title/artist fallback; aggregate by key |
| Infinite durations / whitespace metadata accepted | Explicit finite positive duration and trimmed required names |
| Power BI decimal conversion corrupted minutes | Locale-explicit M query; DAX durations from integer milliseconds |
| Top-ten share removed artist selection only in numerator | Matched ALLSELECTED population, deterministic artist tie breaker |
| Event-end timestamps described as starts | End-time definition, Madrid offset and attribution limitation documented |
| CSV re-read normalized the local timestamp back to UTC | Read local timestamp as text before rewriting; actual-output verification asserts the Madrid offset survives |
| Partial-year claims implied seasonality and preference intent | Descriptive language, partial-month caveat, numeric concentration shares |
| Fixed narrative numbers / Spanish navigation | Dynamic summary, English home/navigation/calendar labels |
| KPI HTML displayed as code | Explicit raw HTML output; four real card elements verified |
| Raw JSON tracked; legacy public HTML | Raw JSON untracked, local copy retained; old public page replaced; history not rewritten |
| Missing audit and actual tests | Local provenance/exclusion audit, synthetic regression and aggregate reconciliation |
| Weekly chart specified daily field; album blanks | Monday Week Start and DISTINCTCOUNTNOBLANK documented |

## Fresh verification evidence

- `Rscript tests/test_pipeline.R`: PASS, including UTC/local year boundary,
  spring/autumn DST, invalid/zero/infinite/malformed duration, whitespace metadata,
  optional/missing flags, empty result, URI metadata variants, missing-URI
  separation and exact duplicate counting.
- `Rscript R/99_run_pipeline.R`: PASS, actual local source processed and all
  seven aggregate tables reconcile in events/minutes with the event fact.
- `Rscript R/03_verify_metrics.R`: also executed inside the pipeline/render.
- Current totals: 13,596 events; 22,401.99465 minutes; 373.3665775 hours;
  2,176 artist names; 4,361 track identities.
- Source audit: 19,996 rows = 6,331 outside year + 3 missing metadata +
  66 invalid/non-positive duration + 13,596 retained. Rules are sequential.
- `quarto render`: exit 0; English index and portfolio generated. Six plots
  and six gt tables present. Browser DOM inspection: four KPI cards with correct
  values, all six plot images loaded, no page-width overflow at inspected desktop
  viewport. Native screenshot tool did not return image bytes to this session;
  this is a DOM/layout check, not a full visual or mobile certification.
- `python scripts/check_agents.py`: PASS for seven roles, two-child limit,
  medium effort/default tier and three read-only role definitions (static only).
- `Rscript -e "renv::status()"`: exit 0, project reported consistent.
- `Rscript scripts/check_publication.R`: PASS for index path exclusions,
  expected HTML cards/methodology, selected private-content patterns and search
  targets limited to index/portfolio. This is not a comprehensive secrets scanner.
- `git diff --check -- . ':!docs'`: PASS for authored changes.
- `git fetch origin`: succeeded; baseline HEAD and origin/main matched.

## Limitations and honest failures

Sandboxed R starts emitted renv cache-lock permission and Windows locale warnings;
tests/pipeline exited 0. Render ran with approved access to the installed Quarto
and R cache. An initial direct PowerShell script invocation was blocked by the
machine execution policy; replaced with an R publication checker without changing
that policy. An ad hoc quoted R command failed before evaluation; it was not used
as evidence. A first rendered KPI block was escaped; fixed and rerendered.

Power BI formulas/M query reviewed as source, not executed in Desktop in this
review. PBIX interactions, native Codex named-role startup, clean-machine renv
restore and GitHub Pages deployment remain unverified. Local raw data is required
for rebuilding the real report. Past Git history still includes the removed JSON.

## Delivery gate and remaining limits

The independent delivery-review agent hit the account usage limit before
returning a verdict. No independent final PASS is claimed. The user explicitly
requested continuation; the primary coordinator performed the final candidate
review and publication checks without a model/account/billing workaround.

The staged manifest contains source, tests, agent contracts, renv lock/bootstrap,
documentation and rebuilt public HTML/assets. Raw JSON removal is staged; local
raw input remains. No processed CSV, PBIX, secrets file or environment is staged.
The rebuilt site intentionally removes obsolete generated page/assets; historical
R/QMD source files remain unchanged.

Generated Quarto/vendor files and the unmodified renv bootstrap retain upstream
whitespace; authored files pass the whitespace gate. Statistical-review findings
are addressed in source and documented tests, with Power BI runtime verification
explicitly pending. The primary review accepts this scoped repository delivery,
not an independently certified Power BI report or native-agent runtime.
