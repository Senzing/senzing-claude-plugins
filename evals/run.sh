#!/usr/bin/env bash
# Run the plugin's behavioral eval suite — the SAME entry point locally and in CI.
#
# Why this exists: the suite sat at the repo root for months while CI ran
# `claude plugin eval ./plugins/senzing`, which only discovers `<plugin>/evals/`. Zero cases
# were ever found, and the job was `continue-on-error` behind `workflow_dispatch`, so nothing
# could fail. This script (1) asserts the discovered case count equals the case directories on
# disk, (2) refuses to treat the early-access gate message as a pass, and (3) propagates the
# CLI's threshold exit code.
#
# The cases live at the repo root AGAIN -- out of the directory the plugin-directory scanner
# reads -- but this time the CLI is handed a STAGED plugin tree with the suite copied into
# it, so discovery still finds every case and the count assertion still proves it did. See
# the staging block below; never go back to pointing the CLI at ./plugins/senzing directly.
#
# Scoring is NOT the CLI's blended average — see gate.py next to this file. Deterministic
# graders (regex / tool_used / file_exists / tool_order) must ALL pass in EVERY run; the llm
# judge is scored separately against its own threshold and can neither mask nor be masked by
# them. The CLI is therefore run with `--threshold 0`: it grades, gate.py decides.
#
# Usage: evals/run.sh [--case <glob>] [extra claude-plugin-eval args...]
# Env:   EVAL_RUNS (default 2)  EVAL_MAX_COST_USD (default 75)
#        EVAL_JUDGE_THRESHOLD (default 0.8; EVAL_THRESHOLD honored as the old name)
#        EVAL_JUDGE_ENFORCE=1 makes the judge score a hard gate too (default: reported only)
#        EVAL_CONCURRENCY (default 3)  EVAL_JSON (default <evals>/results/ci.json)
#        EVAL_MODEL, EVAL_JUDGE_MODEL (both default claude-sonnet-5-6)
#        EVAL_RETRY_FAILED (default 1): re-run each FAILED case once; 0 disables (issue #79)
#        EVAL_SUMMARY_TITLE (default "Behavioral eval"): GITHUB_STEP_SUMMARY heading
# Needs: ANTHROPIC_API_KEY (or a logged-in claude), the sandbox backend for Bash grants
#        (macOS: built in; Linux: bubblewrap + socat), and network to mcp.senzing.com.
set -euo pipefail

# Load local credentials so the suite can be run WITHOUT pushing to CI.
# A CI-only eval means every iteration costs a push plus ~55 minutes of queue,
# which is how a one-line fix turned into an hour repeatedly. Run it here first.
#
# ~/.env is the standard location across the Senzing MCP repos, and it is
# deliberately OUTSIDE every checkout: this repo is public, so a key living in
# the tree is one `git add -A` away from being published. The in-repo
# .env.local is honored second for per-repo overrides and is gitignored.
# CI has neither file and uses the ANTHROPIC_API_KEY repo secret instead.
for _env_file in "$HOME/.env" "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/.env.local"; do
  if [ -f "$_env_file" ]; then
    echo "loading credentials from ${_env_file/#$HOME/~}"
    set -a
    # shellcheck disable=SC1090
    . "$_env_file"
    set +a
  fi
done

# Validate the key POSITIVELY -- it must look like a real Anthropic key --
# rather than blocklisting placeholder shapes. A blocklist only catches the
# junk you thought of: a `pbpaste` that had the wrong thing on the clipboard
# wrote 347 characters of prose here, which matched no placeholder pattern,
# passed a bare -z check, and would have failed later as an opaque auth error
# far from the cause. Anthropic keys are `sk-ant-` + a long opaque tail and
# contain no whitespace, so require exactly that.
_key_ok=1
case "${ANTHROPIC_API_KEY:-}" in
  sk-ant-*) : ;;
  *) _key_ok=0 ;;
esac
# Reject embedded whitespace/newlines (a multi-line paste) and absurd lengths.
case "${ANTHROPIC_API_KEY:-}" in *[[:space:]]*) _key_ok=0 ;; esac
_key_val="${ANTHROPIC_API_KEY:-}"
_key_len=${#_key_val}
if [ "$_key_len" -lt 40 ] || [ "$_key_len" -gt 300 ]; then
  _key_ok=0
fi
if [ "$_key_ok" -eq 0 ]; then
  if [ "${CI:-}" = "true" ]; then
    echo "ERROR: ANTHROPIC_API_KEY is unset in CI." >&2
    echo "This job must FAIL rather than skip — an eval that passes by not running" >&2
    echo "is how this suite stayed green for its entire existence. Set the secret." >&2
    exit 1
  fi
  cat >&2 <<'NO_KEY_HELP'
ERROR: ANTHROPIC_API_KEY is unset or is a placeholder.

Set it in $HOME/.env -- outside every repo, so it cannot be committed:

  printf 'ANTHROPIC_API_KEY: ' && read -rs K \
    && printf 'ANTHROPIC_API_KEY=%s\n' "$K" > "$HOME/.env" \
    && chmod 600 "$HOME/.env" && unset K

That form prompts for the value, so the key never reaches shell history or a
terminal transcript. It uses a separate printf for the prompt because read's
-p flag is bash-only -- under zsh (the default shell on macOS) `read -p`
fails with "no coprocess" and the && chain silently aborts, leaving whatever
was in the file before. Do NOT paste a literal key onto a command line: a
documented example string was copied verbatim into $HOME/.env once already,
and a non-empty placeholder is worse than an empty one -- it survives a bare
emptiness check and then fails as an opaque auth error far from the cause.
NO_KEY_HELP
  exit 1
fi

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$here/.." && pwd)"
eval_dir_name="$(basename "$here")"
results_dir="$here/results"
json_out="${EVAL_JSON:-$results_dir/ci.json}"
judge_threshold="${EVAL_JUDGE_THRESHOLD:-${EVAL_THRESHOLD:-0.8}}"
mkdir -p "$results_dir" "$(dirname "$json_out")"

# STAGING -- load-bearing, not a convenience.
#
# This suite lives at the REPO ROOT, deliberately: it is 5 MB of test infrastructure and
# 233 of the 256 files that used to sit inside plugins/senzing/, which is the directory
# Anthropic's plugin-directory scanner reads. Its fixtures and harness produced directory
# findings (MCP_FORWARDS_CREDENTIAL_ENV, most of RUNTIME_FETCH_EXEC) about code that never
# ships to a user.
#
# But `claude plugin eval --eval-dir` takes "a relative path of plain directory names ...
# below the plugin" -- an absolute path or one containing `..` is REJECTED -- and the CLI
# only ever discovers cases at <plugin>/<dir>/. The suite sat at the repo root once before
# without this, CI ran `claude plugin eval ./plugins/senzing`, ZERO cases were discovered,
# and the job went green for months (see README.md, "Layout").
#
# So: build a throwaway plugin tree that DOES have the suite inside it, and point the CLI
# at that. The `expected` assertion below and gate.py's own discovery check are what keep
# a staging mistake red instead of vacuous.
stage="$(mktemp -d "${TMPDIR:-/tmp}/sz-eval-stage.XXXXXX")"
# Invoked indirectly by the trap below, which shellcheck cannot see. Two codes on
# purpose: newer shellcheck reports SC2329 ("never invoked"), older reports SC2317
# ("appears unreachable"), and CI runs an older one than a current local install --
# disabling only SC2329 passed locally and failed CI.
# shellcheck disable=SC2317,SC2329
_cleanup_stage() { rm -rf "$stage"; }
trap _cleanup_stage EXIT
plugin_dir="$stage/senzing"
cp -R "$repo_root/plugins/senzing" "$plugin_dir"
cp -R "$here" "$plugin_dir/$eval_dir_name"
# Previous runs' output is not input to this one, and the stage is deleted on exit.
rm -rf "$plugin_dir/$eval_dir_name/results"

# Where the CLI writes aggregate-result.json and the HTML report. WITHOUT this they land
# under the stage dir and are deleted with it, and eval-must-tier.yml's
# `find <results> -name aggregate-result.json` then finds nothing and exits 0 -- a vacuous
# pass, which is the exact failure class the staging comment above describes. Timestamped
# so repeated local runs do not overwrite each other, matching the CLI's own default shape.
out_dir="$results_dir/$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$out_dir"

# Every immediate child directory holding a prompt.md or case.yaml is a case.
#
# When the caller narrows the run with `--case <glob>`, count only the cases that
# glob selects. Counting all of them made every single-case run exit 2 with
# "structural: cases missing" from gate.py — the run graded correctly and then
# reported a false structural failure, which is why CI appends `|| true` to its
# canary. That made the cheapest possible feedback loop (one case, N runs, a few
# dollars) unusable, and left CI as the only place a flake could be observed.
case_glob=""
prev=""
for a in "$@"; do
  if [ "$prev" = "--case" ]; then case_glob="$a"; fi
  case "$a" in --case=*) case_glob="${a#--case=}" ;; esac
  prev="$a"
done

expected=0
for d in "$here"/*/; do
  [ -d "$d" ] || continue
  [ -f "$d/prompt.md" ] || [ -f "$d/case.yaml" ] || continue
  if [ -n "$case_glob" ]; then
    name="$(basename "$d")"
    # shellcheck disable=SC2254  # the glob is intentionally a pattern, not a literal
    case "$name" in $case_glob) ;; *) continue ;; esac
  fi
  expected=$((expected + 1))
done
if [ -n "$case_glob" ] && [ "$expected" -eq 0 ]; then
  echo "::error::--case '$case_glob' matched no case directory under $here" >&2
  exit 1
fi
if [ "$expected" -eq 0 ]; then
  echo "::error::no eval cases found under $here" >&2
  exit 1
fi
echo "== $expected eval case(s) on disk under $here =="
echo "== staged plugin tree: $plugin_dir (eval dir: $eval_dir_name) | results: $out_dir =="
judge_model="${EVAL_JUDGE_MODEL:-claude-sonnet-5-6}"
echo "== subject model: ${EVAL_MODEL:-claude-sonnet-5-6} | judge model: ${judge_model} =="

# The early-access rollout is a per-organization server-side flag that a headless CI runner
# cannot receive; this is the CLI's own documented enablement variable for that situation
# (see the text `claude plugin eval` prints when enabled). Harmless where already enabled.
export CLAUDE_CODE_WALNUT_SPIRE="${CLAUDE_CODE_WALNUT_SPIRE:-1}"

# The plugin's MCP server is a public hosted endpoint, so the cases run against the REAL server
# (--mocks off) — the graders check that real tool calls happened. Bash/Write are granted so
# doctor can probe the host and build can write a file; the two WebFetch domain grants open the
# sandbox network to the hosts the skills need (doctor's reachability probe + resource fetches).
args=(
  "$plugin_dir"
  --eval-dir "$eval_dir_name"
  --ablation none
  --scaffold
  --mocks off
  --allow-tools "mcp__plugin_senzing_senzing__*" Bash Write \
                "WebFetch(domain:mcp.senzing.com)" "WebFetch(domain:raw.githubusercontent.com)"
  # Pin BOTH models. Neither was set before, which made the suite unreproducible:
  # --model defaulted to whatever the CLI resolved in that environment (a logged-in
  # user locally vs. an API key in CI can differ), and --judge-model defaulted to
  # haiku. So a local pass and a CI pass were not the same measurement, and the
  # branch's "weak-model routing 17/20 -> 20/20" number could drift underneath it.
  # The judge matters as much as the subject: poc-planner-grounded asks for subtle
  # calls (arithmetic-extrapolation fabrication, a bare "TBD — decided by" with
  # nothing after it) and a judge that misses them fails OPEN.
  # --judge-model is global, so this applies suite-wide, not per case.
  --model "${EVAL_MODEL:-claude-sonnet-5-6}"
  --judge-model "${judge_model}"
  --runs "${EVAL_RUNS:-2}"
  # Deliberately 0 — the CLI must NOT issue the verdict. Its --threshold is compared against
  # a single blended score: the fraction of a case's graders that passed, judge and
  # deterministic averaged together. At 0.8 that said "20% of my own assertions may fail",
  # which is a coherent statement about a judge's opinion and nonsense about `skill-fired`.
  # It let a passing judge carry a FAILING deterministic assertion over the line (at 42a2ed0
  # the suite reported 14/14 with four deterministic assertions red). gate.py below splits
  # the two and owns the exit code; 0 here keeps the CLI grading and out of the deciding.
  --threshold 0
  --max-cost-usd "${EVAL_MAX_COST_USD:-75}"
  --no-publish
  --json "$json_out"
  --output-dir "$out_dir"
)
# Flags that newer CLIs add; probe --help so an older local install still runs the suite.
# --trust-plugin is REQUIRED on a headless runner (a non-TTY run is refused without it).
help_text="$(claude plugin eval --help 2>&1 || true)"
case "$help_text" in *--trust-plugin*) args+=(--trust-plugin) ;; esac
case "$help_text" in *--concurrency*)  args+=(--concurrency "${EVAL_CONCURRENCY:-3}") ;; esac
# --output-dir is NOT optional here (see the out_dir comment above): the suite runs against
# a throwaway staged plugin tree, so a CLI that cannot be told where to write would put the
# results inside it and they would be deleted with the stage. Fail loudly rather than run.
case "$help_text" in
  *--output-dir*) : ;;
  *) echo "ERROR: this claude CLI has no --output-dir; the staged run would discard its own results." >&2
     exit 1 ;;
esac

# --keep-temp is LOAD-BEARING, not a debugging nicety. gate.py reads each run's trace.jsonl to
# prove the Senzing MCP was actually connected in that session, and the CLI writes that trace
# INSIDE the scaffold dir it deletes on exit unless this flag is set (`--keep-temp  Preserve
# scaffold dirs for debugging`). gate.py now FAILS a run whose traces it could not read rather
# than passing on no evidence, so keeping them is part of running the suite -- not something
# every caller must remember. CI passes it too; this appends it only when neither the caller
# nor an older CLI already covered it, so the flag is never duplicated and never invented.
case " $* " in
  *" --keep-temp "*) : ;;
  *) case "$help_text" in *--keep-temp*) args+=(--keep-temp) ;; esac ;;
esac

# CLI FLOOR -- not a style preference, a correctness gate. Every CLI before 2.1.269 wrote
# its own sandbox config with //tmp and //private/tmp in denyWrite, the PARENT of the
# //private/tmp/e-XXXX allowWrite roots it had just scaffolded for the run; macOS seatbelt
# is last-match-wins, so EVERY Bash write in the suite was denied and doctor/install/
# analyze/demo were graded on a host they could not touch. The floor is now the CI pin:
# the 5.6 models need 2.1.354 or later. A stale local CLI must fail
# loudly here rather than quietly grade a read-only Bash. CI pins the same version.
min_cli="2.1.358"
cli_version="$(claude --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)"
# Suffixes are normal ("2.1.278 (Claude Code)"); compare the three numeric fields only.
_ver_key() { awk -F. '{ printf "%d%03d%03d\n", $1, $2, $3 }' <<<"$1"; }
if [ -z "$cli_version" ]; then
  echo "ERROR: could not parse a version from \`claude --version\` (need >= $min_cli)." >&2
  exit 1
fi
if [ "$(_ver_key "$cli_version")" -lt "$(_ver_key "$min_cli")" ]; then
  echo "ERROR: claude CLI $cli_version is below the $min_cli floor this suite requires." >&2
  echo "CLIs before 2.1.354 do not support the 5.6 models this suite pins, and those before" >&2
  echo "2.1.269 also deny every Bash write in the eval scaffold, so the skills would be" >&2
  echo "graded on a read-only filesystem." >&2
  echo "Upgrade: npm install -g @anthropic-ai/claude-code@$min_cli" >&2
  exit 1
fi
echo "== claude CLI $cli_version (floor $min_cli) =="

# Next to the result JSON, so a retry (below) does not overwrite the first attempt's log.
# The default EVAL_JSON keeps this at results/ci.log, where it always was.
log="${json_out%.json}.log"
set +e
claude plugin eval "${args[@]}" "$@" 2>&1 | tee "$log"
rc=${PIPESTATUS[0]}
set -e

if grep -q 'currently in early access' "$log"; then
  echo "::error::claude plugin eval is still gated (early access) on this runner — the suite did NOT run. Enablement variable CLAUDE_CODE_WALNUT_SPIRE=1 was set; check the CLI version / rollout." >&2
  exit 1
fi
if [ ! -s "$json_out" ]; then
  echo "::error::no result JSON at $json_out (exit $rc) — the suite did not run to completion" >&2
  # NEVER exit 0 here. `rc` is always set (rc=${PIPESTATUS[0]} above), so the old
  # `exit "${rc:-1}"` propagated a CLI exit of 0 and the job went GREEN having graded
  # nothing -- an `::error::` annotation alone does not fail a GitHub Actions step.
  # No result JSON means the suite did not run, which is a failure whatever the CLI said.
  if [ "$rc" -ne 0 ]; then exit "$rc"; fi
  exit 1
fi

# The verdict: two independent gates (deterministic hard, judge scored) plus the discovery
# and partial-run checks. gate.py is unit-tested offline by scripts/check-eval-gate.py, which
# check.sh runs on every commit — so the scoring logic itself never needs a paid run to verify.
retry_file="${json_out%.json}.retry"
gate_args=("$json_out" "$expected" --judge-threshold "$judge_threshold"
           --summary-title "${EVAL_SUMMARY_TITLE:-Behavioral eval}")
# Ask for the retry list only when this run may act on it (see the retry block below).
if [ "${EVAL_RETRY_FAILED:-1}" != "0" ] && [ -z "$case_glob" ]; then
  gate_args+=(--retry-list "$retry_file")
fi
if [ -n "${EVAL_JUDGE_ENFORCE:-}" ] && [ "${EVAL_JUDGE_ENFORCE}" != "0" ]; then
  gate_args+=(--enforce-judge)
fi
set +e
python3 "$here/gate.py" "${gate_args[@]}"
gate_rc=$?
set -e

# ONE RETRY OF THE FAILED CASES (issue #79). One un-retried agent run used to decide the
# gate, so version-only sync PRs went red on whichever case drew a bad sample that time
# (`build` making no MCP call in 1 of 2 runs; `poc-planner-grounded` under the judge line).
# Each case gate.py listed is re-run ONCE through this same script -- same staging, same
# models, same --runs, graded by the same gate.py with the same thresholds -- and the suite
# fails if ANY of them fails again. Nothing is averaged across attempts: the retry must pass
# the whole gate on its own. gate.py lists nothing after a suite-level failure (cases
# missing, partial run, no readable trace), so those still fail outright.
#
# Not retried when the caller narrowed the run with --case (a targeted run, e.g. the CI
# canary, wants the raw answer) or when EVAL_RETRY_FAILED=0. The first attempt's failures
# are always reported as a ::warning:: even when the retry passes, so a flaky case stays
# visible instead of being absorbed.
if [ "$gate_rc" -ne 0 ] && [ "${EVAL_RETRY_FAILED:-1}" != "0" ] && [ -z "$case_glob" ] \
   && [ -s "$retry_file" ]; then
  retry_rc=0
  retried=()
  still_failing=()
  while IFS= read -r retry_case; do
    [ -n "$retry_case" ] || continue
    retried+=("$retry_case")
    echo "== RETRY (once): $retry_case failed the first attempt; re-running it =="
    set +e
    EVAL_RETRY_FAILED=0 EVAL_JSON="$results_dir/retry-$retry_case.json" \
      EVAL_SUMMARY_TITLE="${EVAL_SUMMARY_TITLE:-Behavioral eval} - retry of $retry_case" \
      bash "$here/run.sh" --case "$retry_case" "$@"
    one_rc=$?
    set -e
    if [ "$one_rc" -ne 0 ]; then
      still_failing+=("$retry_case")
      if [ "$retry_rc" -eq 0 ]; then retry_rc=$one_rc; fi
    fi
  done < "$retry_file"
  if [ "${#still_failing[@]}" -ne 0 ]; then
    echo "::error::failed on BOTH attempts: ${still_failing[*]} — not a one-off sample" >&2
    exit "$retry_rc"
  fi
  echo "::warning::FLAKY, passed on retry: ${retried[*]} failed the first attempt (gate exit $gate_rc) and passed a full re-run. See the first attempt's verdict above and its traces in the artifact." >&2
  exit "$rc"
fi

# A gate failure wins; otherwise propagate whatever the CLI itself said (a crash, a budget
# abort). The CLI's own --threshold is 0, so its exit code no longer carries a score verdict.
if [ "$gate_rc" -ne 0 ]; then exit "$gate_rc"; fi

exit "$rc"
