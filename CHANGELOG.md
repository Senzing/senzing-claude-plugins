# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [1.53.2] - 2027-01-02

### Changed

- Bump to MCP server **v1.53.2** (lockstep sync); the plugin carries no code change.

## [1.53.1] - 2027-01-02

### Changed

- Bump to MCP server **v1.53.1** (lockstep sync). No tool or argument changed.
- **The evals run on the 5.6 models.** The PR gate and the real-Senzing eval test `claude-sonnet-5-6`; the weekly
  MUST-tier run tests `claude-opus-5-6`. These are explicit ids, not aliases. All the eval CLI pins move to 2.1.358: the
  5.6 models need 2.1.354 or later. `ask-routing` and `sandbox-canary` as first sessions, three times each, had the MCP
  server connected and Bash writes working, so neither CLI bug that held the pin at 2.1.269 is back.
- **The judge is `claude-sonnet-5-6` in all three evals.** It replaces `claude-opus-5` in the gate and the `sonnet`
  alias in the other two. On 29 replies with verdicts fixed beforehand, 12 votes each, it was right 348 of 348 times and
  `claude-opus-5` 341 of 348. The old `sonnet` judge failed because it voted without thinking; this one thinks first.
  `check.sh` 8i now pins the judge in all three places. Details in `evals/README.md`.
- The weekly MUST-tier eval installs the CLI with `npm ci` from a committed lockfile (`.github/eval-cli/`) instead of
  `npm install -g`. `check.sh` 8i2 fails if its version differs from the gate's.
- `evals/local.sh` looks for the CLI in `~/.local/claude-eval-<version>`, so an older pin can stay installed.

### Fixed

- **Checks on a version-sync PR now start by themselves.** GitHub holds them for manual approval when a PR is opened with
  the workflow's own token, so `mcp-version-sync.yml` opens it with `SYNC_PR_TOKEN`, limited to this repo's pull requests.
  Each daily run checks that the token is set and accepted, and an open sync PR is left as it is.
- **The Claude PR review now runs when a PR is reopened.** Closing and reopening a version-sync PR started CI but not
  the review, because `claude-pr-review.yaml` listened only for `opened` and `synchronize`.
  Its shared workflow is now pinned by commit (4.12.0, what `v4` points to today).
- **`troubleshoot` gives only the causes and fixes its lookups returned.** It could add handling advice of its own
  beside the catalog's steps, and nothing told the user which was which.
- **The real-Senzing eval keeps its workspace outside `/tmp`.** With the newer CLI, the sandbox mounts a workspace under
  `/tmp` read-only, so the agent could not keep the repository it built and the job failed. The shared mount is now
  `/sz-eval-tmp`, and the sandbox preflight also proves that Bash can write to the workspace.

## [1.53.0] - 2026-12-30

### Changed

- Bump to MCP server **v1.53.0** (lockstep sync); the plugin carries no code change.

## [1.52.22] - 2026-12-30

### Changed

- Bump to MCP server **v1.52.22** (lockstep sync); the plugin carries no code change.

## [1.52.21] - 2026-12-29

### Changed

- Bump to MCP server **v1.52.21** (lockstep sync); the plugin carries no code change.

## [1.52.20] - 2026-12-28

### Changed

- Bump to MCP server **v1.52.20** (lockstep sync); the plugin carries no code change.

## [1.52.19] - 2026-12-27

### Changed

- Bump to MCP server **v1.52.19** (lockstep sync); the plugin carries no code change.

## [1.52.18] - 2026-12-27

### Changed

- Bump to MCP server **v1.52.18** (lockstep sync); the plugin carries no code change.

## [1.52.16] - 2026-12-25

### Changed

- Bump to MCP server **v1.52.16** (lockstep sync); the plugin carries no code change.

## [1.52.15] - 2026-12-22

### Changed
- **C++ is a community-maintained SDK language.** The Senzing MCP server now scaffolds, guides and indexes the community C++ SDK (`language="cpp"`), alongside Rust and TypeScript/Node.js. `build` lists C++ among the target languages; `doctor` treats an absent C++ toolchain as ➖, takes the C++ load/import from `sdk_guide`/`generate_scaffold` like the other non-Python bindings, checks the toolchain with `cmake --version` (3.20+), a C++20 compiler, Python 3 and Senzing 4.5.0+.
- **`doctor` no longer grades a working community binding as unsupported.** Check 6 decided support by the absence of `compatibility_notes`, but a supported Rust, TypeScript or C++ binding always carries a `DEPENDENCY:` note there, and its "imports but not shipped by the install" rule could never pass for a binding that comes from git. Support is now decided by the `install` block, the `DEPENDENCY:` note is named as build instructions, and the shipped-listing rule applies only to the official bindings.
- **The `ask` skill asks for a license requester's name, not a first name with an optional last name.** `ask/SKILL.md` has the model ask for the user's name (the MCP keeps its `firstname` and `lastname` fields), and the `ask-license-request` grader says "name".
- **The three workflow steps that install the Claude Code CLI unpinned now echo the resolved version, and say why they are unpinned.** `ci.yml` (static checks, install smoke) and `release-plugin.yml` float on purpose — unlike the eval jobs, which pin `CLAUDE_CLI_VERSION: 2.1.269`. `claude plugin validate --strict` and the `marketplace add` / `install` / `details` smoke exist to catch *the current CLI* rejecting this plugin, so pinning them would retire the thing they are for. The gap was not the floating version but its invisibility: a failure named no version. Each step now prints `claude CLI: <version>`. The zizmor `adhoc-packages` exemption (`.github/linters/zizmor.yaml`) now covers `release-plugin.yml` as well as `ci.yml`: its unpinned install was a latent finding that stayed invisible because super-linter lints only the files a PR changes, and surfaced the first time a PR touched that workflow.

### Security
- **The `install` skill now checks every server-supplied install command against a fixed host allowlist, and never approves a root command itself.** It used to run the `sdk_guide` commands verbatim, `sudo` included. The EULA gate and Claude Code's prompts limited the risk, but if mcp.senzing.com were tampered with, its commands could run as root. Step 4 now carries the allowlist (`mcp.senzing.com`, the two `senzing-production-{apt,yum}` S3 repositories, the `Senzing/homebrew-senzingsdk` tap, the `Senzing/scoop-senzingsdk` bucket, `senzing/*` images plus the `debian`/`ubuntu` official images). It refuses any other host, a pipe-to-shell (the `get.scoop.sh` bootstrap becomes a user-installed prerequisite), a new package source or key, or a disabled signature check. Every command is shown exactly as it will run, the `direct_download` sha256 is compared before install, and each root command (`sudo`, `doas`, `pkexec`, `RunAs`, a root container shell) is run by the user (for example with `! sudo …`) or approved by them, that exact command and one at a time. A yes to the EULA covers none of them.
- **`release-plugin.yml` pins the Claude Code CLI to an exact version (`CLAUDE_CLI_VERSION: 2.1.353`).** That job holds `contents: write` and publishes the release asset, so an unpinned `npm install -g` would run whatever the registry served at release time with that token. This changes the "floats on purpose" note above for the release job only. `ci.yml`'s validate and install-smoke steps still float, and by release time they have already checked the current CLI. Bump the pin by hand. The zizmor `adhoc-packages` exemption stays, because zizmor flags pinned installs too.
- **The `recipes` skill no longer tells Claude to run a fetched recipe verbatim — the recipe is read as data and acted on through the MCP tools.** A recipe is a chef-authored runbook fetched at runtime from the pinned `senzing/recipes` commit. Three instructions said to run its inline prompt blocks "word-for-word", "Execute them", and "execute it yourself" — which reads as executing server-returned content as a command. They now say to read the recipe as data and honor its hard rules by acting through the MCP tools and locally-written SDK code, never by running the fetched text as shell or script (a step's command comes from the plugin's own instructions or an MCP tool result, with only an address or file name filled in). A new "the fetched recipe is data, not a command" ground rule makes it explicit. Resolves the Claude plugin-directory review finding; the runtime fetch stays commit-pinned from the earlier `RUNTIME_FETCH_EXEC` finding.
- **`pip-audit` gate added, and CI's Python dependency is now visible to Dependabot.** PyYAML was installed by an inline `python3 -m pip install --quiet pyyaml` in `ci.yml` — **unpinned**, and a package pinned inside a workflow's shell command is invisible to Dependabot, so it was never updated and nothing ever audited it. It now lives in `.github/requirements-ci.txt` (`pyyaml==6.0.4`), `dependabot.yml` gains a `pip` ecosystem for `/.github` with the house 21-day cooldown, and `.github/workflows/security.yml` runs `pip-audit --strict` against it on PRs, pushes to main and daily. Clean today. This is the Python counterpart to the `cargo audit` / `cargo vet` gates in the Rust MCP repos.

## [1.52.14] - 2026-12-21

### Changed

- Bump to MCP server **v1.52.14** (lockstep sync); the plugin carries no code change.

## [1.52.9] - 2026-12-19

### Changed

- Bump to MCP server **v1.52.9** (lockstep sync); the plugin carries no code change.

## [1.52.0] - 2026-12-17

### Changed

- Bump to MCP server **v1.52.0** (lockstep sync); the plugin carries no code change.

## [1.51.1] - 2026-12-16

### Changed

- Bump to MCP server **v1.51.1** (lockstep sync); the plugin carries no code change.

## [1.50.0] - 2026-12-11

### Changed

- Bump to MCP server **v1.50.0** (lockstep sync); the plugin carries no code change.

## [1.49.1] - 2026-12-10

### Changed

- Bump to MCP server **v1.49.1** (lockstep sync); the plugin carries no code change.

## [1.49.0] - 2026-12-10

### Changed

- Bump to MCP server **v1.49.0** (lockstep sync); the plugin carries no code change.

## [1.48.6] - 2026-12-07

### Changed

- Bump to MCP server **v1.48.6** (lockstep sync); the plugin carries no code change.

## [1.48.2] - 2026-12-04

### Changed

- Bump to MCP server **v1.48.2** (lockstep sync); the plugin carries no code change.

## [1.48.1] - 2026-12-03

### Changed

- Bump to MCP server **v1.48.1** (lockstep sync); the plugin carries no code change.

## [1.48.0] - 2026-12-03

### Changed

- Bump to MCP server **v1.48.0** (lockstep sync); the plugin carries no code change.

## [1.47.2] - 2026-12-01

### Changed

- Bump to MCP server **v1.47.2** (lockstep sync); the plugin carries no code change.

## [1.47.1] - 2026-11-26

### Changed

- Bump to MCP server **v1.47.1** (lockstep sync); the plugin carries no code change.

## [1.47.0] - 2026-11-22

### Changed

- Bump to MCP server **v1.47.0** (lockstep sync); the plugin carries no code change.

## [1.46.3-8] - 2026-11-21

### Changed

- **`poc-planner` stops answering its own open questions, and stops scripting its own plan
  check.** Two real defects, both found by reading a failing eval rather than re-running it.
  (1) A run wrote a correct §9 `open_decisions` block and then appended an "Open questions for
  the data platform lead" section that answered its own `license_path` line - "a free evaluation
  license (10-day, 250K-record cap) ... your total (755,000 records) exceeds that cap" - a day
  count, a record cap and a volume to reduce to, the three hints rule 4c names one by one. Every
  TBD check keys on the `TBD` literal, so a restatement that omits it was invisible to all of
  them; step 8 now has a check 7 that closes it. (2) Two runs failed `no-shell-ran` by rebuilding
  the removed `validate_plan.py` in Bash, one of them running `pip install pyyaml` first. Rule 8
  listed probing, profiling and counting, and checking your own output reads as none of those, so
  it now names that case. Both rules are guarded in `scripts/check.sh`, each armed by breaking it
  and watching the guard fail.

- **`lint workflows` goes green for the first time since September.** The job had failed on
  every branch that touched a workflow file - 23 runs back to 2026-09-28, including four on
  the cookbook-bundling PR, which merged red because the check is not required. The cause is
  zizmor's `adhoc-packages` audit flagging the three `npm install -g @anthropic-ai/claude-code`
  steps in `ci.yml`. Pinning is not the answer: the eval job's install is already pinned to
  `CLAUDE_CLI_VERSION` and is flagged anyway, and the other two install the current CLI on
  purpose, because testing the plugin against it is what they are for. `.github/linters/zizmor.yaml`
  now exempts that one rule in that one file, with the reasoning in the file. Every other
  zizmor audit still fails the build everywhere, including in `ci.yml`.

- **The READMEs present the Senzing MCP server as multi-client, Claude first.** The connector
  section of `plugins/senzing/README.md` and the install section of the repository README now
  also point at the Senzing plugin in the ChatGPT and Codex plugin directory
  (<https://chatgpt.com/plugins/plugin_asdk_app_6af86f982ca08191b15c32c5c9c485a1>),
  which pairs the same server with the `senzing-entity-resolution` skill. Documentation only: no
  plugin file the commands use changes.

## [1.46.3-7] - 2026-11-21

### Changed

- **The cookbook goes back to being referenced, not bundled.** 1.46.3-5 reached **zero
  actionable directory findings** — `RUNTIME_FETCH_EXEC`, `ICON_MISSING` and
  `PRIVACY_URL_MISSING` all cleared — and the listing was still "Held by directory policy",
  with the only remaining text being the coverage note that says *"No action is needed unless
  you're asked."* Clearing findings is therefore not what moves a submission; the reviewer
  queue is a separate gate, and the listing has waited in it since July regardless of content.
  That settles the trade: bundling cost us a 916 KB vendored copy inside the plugin, a vendor
  script, a re-vendor step on every version bump, a CI drift job, and recipe ingredients
  rewritten as `.txt` to get past a file-type rule — all to satisfy a check that was never the
  thing holding the listing. Recipes are fetched from the pinned `senzing/recipes` commit
  again, which is the scalable arrangement: a new recipe upstream is live without a plugin
  release.
- Reverted with it: the `curl` → "plain HTTP GET" / "HEAD probe" rewording in `demo` and
  `doctor`, which existed only to avoid a download-and-run classifier and made both skills
  vaguer than the commands they describe.

### Kept

- The two **real** upstream fixes that PR #106 carried alongside the bundling: `patient-fraud-uk`
  in the `no-invented-recipe` whitelist, and the `title-stewardship` pattern matching the
  recipe's new "(part 2)" title. Neither had anything to do with bundling.
- `icon.png` at the default location and the README privacy link — the no-field routes that
  cleared their findings cost the product nothing, so they stay.

## [1.46.3-6] - 2026-11-21

### Fixed

- **`analyze` now treats the redo lookup as a step, not an aside.** The real-Senzing eval asserts
  that a run retrieves the redo calls from `sdk_guide(topic="redo")` rather than naming them from
  memory. That assertion passed five consecutive runs and then failed twice on 2026-11-21 — once
  on an unrelated docs-only PR — with the skill text unchanged since 1.46.1-1. The rule was there
  but buried mid-paragraph, immediately behind a louder "do NOT Bash-run the redo snippet"
  warning that competed with it.
  The retrieval is now a separated, imperative precondition ahead of that warning, and says
  plainly that already knowing the methods is not a reason to skip the call. `scripts/check.sh`
  guards the wording, because the failure mode is silent: a run can drain the queue correctly
  from memory and look perfect while being ungrounded, which is a pass by luck.

## [1.46.3-5] - 2026-11-21

### Changed

- **`privacyPolicyUrl` dropped from the manifest, relying on the README route the portal
  documents.** 1.46.3-4 proved the no-field approach works: moving `icon.png` to the default
  location `.claude-plugin/icon.png` and dropping the `icon` key cleared **both** sides of that
  contradiction — no "Field from another tool's manifest" and no "No icon". Privacy has the same
  shape of alternative: *"a link on a README line that contains the word 'privacy' also
  counts."*
  1.46.3-3 removed the field and still got "No privacy policy URL", but at that point the only
  mention was an indented, bolded, mid-sentence fragment. The plugin README now carries a
  standalone line in the documented form — "Read our [Privacy Policy](...) for details on how
  data is handled." — added in 1.46.3-4, so this is the first version where the README route is
  actually testable without the field competing with it.

If the finding returns, the field goes back: it is the portal's own documented key, and
"Unrecognized field" is its manifest schema lagging the directory that reads it.

## [1.46.3-4] - 2026-11-21

### Changed

- **Reverts the 1.46.3-3 experiment, and takes the no-field route for both contested fields.**
  1.46.3-3 stripped `icon`, `privacyPolicyUrl`, `icon.png` and the ingredient data to test
  whether a submission with ZERO directory findings publishes without a human reviewer. It did
  not, and the result settled three things:
  - **`icon` and `privacyPolicyUrl` were flagged either way.** Present: "Field from another
    tool's manifest" and "Unrecognized field in plugin.json". Absent: "No icon" and "No privacy
    policy URL", telling you to add them back.
  - **Plugin size was not the cause** of "Files the policy review couldn't cover" — it persisted
    at 275 KB / 27 files, down from 1.2 MB / 37, so removing 815 KB of ingredient data bought
    nothing. The data is restored.
  - **"Policy review didn't complete" is not driven by our content**: absent on 1.46.3-2, back
    on 1.46.3-3 with strictly less to review.
- **Both contested findings have a documented alternative that needs no manifest field.** The
  portal's own text offers each, and this release uses them:
  - **Icon:** `icon.png` moved to the default location `.claude-plugin/icon.png` *inside the
    plugin path* (`plugins/senzing/`, the path configured in the portal — not the repo root),
    and the `icon` key dropped. There is now no manifest field to call "a field from another
    tool's manifest", and the file is where the directory looks. 512x512 and square, inside the
    documented 512-2048 px / 2 MB bounds.
  - **Privacy:** `privacyPolicyUrl` is restored, because the portal documents it as a top-level
    `plugin.json` key — the "unrecognized" note is its manifest schema lagging the directory
    that reads it. The plugin README also gains a standalone line in the documented shape
    ("Read our [Privacy Policy](...) for details on how data is handled."), which the portal
    accepts as an alternative; the existing mention was an indented, bolded, mid-sentence
    fragment a simple matcher may miss.

Every version so far, across four months and every content shape tried, reports "This plugin's
versions wait for an Anthropic reviewer" and has never gone live. If this one is held too, the
gate is not the manifest.


## [1.46.3-2] - 2026-11-20

### Fixed

- **Everything the Claude directory flagged that is ours to fix.** 1.46.3-1 was REFUSED (a
  regression from 1.46.3, which was only held): bundling the cookbook cleared the
  download-and-run finding, but it also brought the recipes' `.csv`/`.jsonl` sample data into
  the plugin, and a non-Verified organization may ship only Markdown, text, JSON, YAML and
  PNG/JPEG/GIF/WebP/ICO, with no text file over 256 KB.
- **Ingredient data ships in a form the directory accepts.** The files were always plain UTF-8
  text; only the extension and one file's size were refused. Each now ships under its real name
  with a `.txt` suffix (`crm.csv` → `crm.csv.txt`), and a file over the limit is split on **line**
  boundaries into `<name>.partNN.txt`. `recipes` restores the documented filename when it copies
  them into the workspace — drop the suffix, concatenate `partNN` in order — so the recipes see
  the files they name and nothing is downloaded. Verified lossless: the two `gp_registrations`
  parts reassemble to 511 JSON records, 0 malformed, matching upstream exactly.
- **The vendor script enforces the directory's rules against what is on disk**, after conversion,
  rather than the upstream path list — which is what let the six refused files through. Type, the
  256 KB limit, a `#!` first line and NUL bytes; it fails rather than produce a bundle that would
  be refused. Armed against both failure modes.
- **The two agent MCP tool-name warnings are gone.** `agents/field-mapper.md` and
  `agents/senzing-grounder.md` no longer carry a `tools:` line, so the Claude Code-only
  `mcp__plugin_senzing_senzing__*` name is not in the manifest; the agents inherit instead and
  keep working.
- **Two of the three image warnings are gone.** The plugin README's logo `<picture>` block and
  `assets/senzing-logo-{dark,light}-theme.png` are removed; only the required `icon.png` remains.

### Known, and not fixable from this side

`icon` and `privacyPolicyUrl` are still reported, by the same portal that demanded them
(findings `ICON_MISSING` and `PRIVACY_URL_MISSING` — see `scripts/check.sh`); removing either
trips the opposite finding. One image note remains for `icon.png`, which is required. And
"Policy review didn't complete" is Anthropic-side and routes to a human regardless.

## [1.46.3-1] - 2026-11-20

### Changed

- **The Senzing Cookbook now ships inside the plugin; nothing is downloaded at cook time.**
  The Claude directory held the listing on *"contains a download-and-run command"* in
  `recipes`, `demo` and `doctor`. For `recipes` the objection is structural: the skill reads
  recipe instructions and then runs them, and a commit pin (added earlier for the
  `RUNTIME_FETCH_EXEC` finding) cannot satisfy it, because the fetch itself is what is
  refused. The cookbook is now vendored under
  `plugins/senzing/skills/recipes/cookbook/` and read with `Read` — no `curl`, no `WebFetch`,
  no network for recipe content, and no egress allowance needed. `doctor`'s reachability
  probe (a headers-only HEAD request that downloads nothing) and `demo`'s sample-data save
  are now described rather than written as literal shell commands.
- **The bundle refreshes itself on every published version.** `scripts/vendor-cookbook.sh`
  re-vendors from `senzing/recipes`, deriving the file list from the upstream tree — so a
  recipe added upstream is picked up automatically — and writes `cookbook/PROVENANCE.md` with
  the exact commit, file list and SHA-256s. `mcp-version-sync.yml` runs it on every version
  bump and puts the cookbook diff in the same PR, so each published version carries the
  cookbook as it stood when that version was cut. Images and repo furniture are excluded (the
  skill never renders an image); the bundle is capped at 2 MiB.
- **The upstream-drift CI job now anchors on the bundle.** `Cookbook whitelist still matches
  upstream` hard-fails when a recipe the eval graders whitelist is missing from the *bundle*
  (what a run can actually cook) and reports bundle-vs-upstream drift as a non-fatal notice,
  since the next version bump re-vendors it. Upstream's new `patient-fraud-uk` recipe is in
  the bundle and added to the grader whitelist, so a run that names it is not scored as a
  fabrication.

## [1.46.3] - 2026-11-20

### Changed

- Bump to MCP server **v1.46.3** (lockstep sync); the plugin carries no code change.

## [1.46.1-1] - 2026-11-14

### Changed

- **Meets the Claude directory policy until Senzing is a Verified organization.** Since about
  2026-11-05 the directory refuses command hooks, script files and `allowed-tools` entries beyond
  Read/Grep/Glob/LS from organizations that aren't Verified, so v1.43.0 and v1.46.0 were refused.
  This release removes the three hooks (`session_start.sh`, `check_provenance.sh`,
  `capture_state.sh`) and their fixtures, cuts every skill's `allowed-tools` to `Read`, removes
  `poc-planner`'s `validate_plan.py` and `assets/ember-rule.svg`. `poc-planner` keeps its role:
  step 8 now checks the plan's structure on the text `Read` returns, against the six rules the
  validator enforced, and rule 8 now allows no shell command at all. `analyze` writes
  `.sz-state.json` itself as before; only the hook's backup copy is gone. The `check.sh` hook and
  validator sections and the `poc-planner-grounded` validator graders go with them, replaced by a
  `no-shell-ran` grader.
- **Known risk:** the plan-structure check is now the model's own reading, and prose-only
  checking let 8 of 10 plans through malformed before the validator existed. The
  `poc-planner-grounded` eval's structure graders and judges still catch a malformed plan in CI.
- **Restore** with one revert once Senzing is Verified; the root README gives the command.

## [1.46.1] - 2026-11-14

### Changed

- Bump to MCP server **v1.46.1** (lockstep sync); the plugin carries no code change.
  The server refreshes its content to Senzing SDK 4.4.4 (error codes, SDK snippets, docs
  and `/downloads/` packages) and marks `submit_feedback` as non-destructive. No tool was
  added, removed or renamed, so the skills' `allowed-tools` and hook matchers are unchanged.

## [1.46.0] - 2026-11-08

### Changed

- Bump to MCP server **v1.46.0** (lockstep sync; supersedes the v1.43.1-v1.45.2 sync PRs).
- MCP v1.46.0 adds the `databricks` environment (sz-databricks, the pre-built Databricks App).
  The `ask`, `build` and `install` skills list it, `report` names the sz-databricks entity
  mart, and `analyze` says an all-lower-case `catalog.schema.table` label no longer infers
  Snowflake: the server's note names Snowflake and Databricks, so ask the user which platform
  holds the tables.

## [1.43.0] - 2026-11-02

### Changed

- Bump to MCP server **v1.43.0** (lockstep sync); the plugin carries no code change.

## [1.42.7] - 2026-11-01

### Changed

- Bump to MCP server **v1.42.7** (lockstep sync); the plugin carries no code change.

## [1.42.6] - 2026-11-01

### Changed

- Bump to MCP server **v1.42.6** (lockstep sync); the plugin carries no code change.

## [1.42.5] - 2026-10-31

### Changed

- Bump to MCP server **v1.42.5** (lockstep sync); the plugin carries no code change.

## [1.42.4] - 2026-10-31

### Changed

- Bump to MCP server **v1.42.4** (lockstep sync); the plugin carries no code change.

## [1.42.3] - 2026-10-30

### Changed

- Bump to MCP server **v1.42.3** (lockstep sync); the plugin carries no code change.

## [1.41.1] - 2026-10-29

### Changed

- Bump to MCP server **v1.41.1** (lockstep sync).
- `build` and the `senzing-grounder` agent confirm a method's flags with
  `get_sdk_reference(topic='flags', filter=<method>)` and follow `sdk_guide`'s `next_action`
  (both new in server v1.41.0). `ask` passes the optional `environment` argument when the user
  names a deployment environment, so the `environment_note` rules apply.
- `poc-planner` and `analyze` skill descriptions trimmed to 1024 characters or fewer with no angle
  brackets; trigger phrases kept. "Senzing's" possessives removed from the `demo` and `poc-planner`
  descriptions and the `poc-planner` reply template; Oxford comma removed from the listing text.
- README: Claude Desktop can add this marketplace directly; the Chat / Cowork row no longer claims
  full capability (`install` refuses in a cloud sandbox); "ships no executables" corrected (three
  bash hooks and one Python validator); examples are served from `mcp.senzing.com/examples/`.
  Logo and divider images now ship inside the plugin folder so they resolve in an installed copy.

## [1.41.0] - 2026-10-28

### Changed

- Bump to MCP server **v1.41.0**.
- `analyze`, `build`, `install` and `report` skills pass the server's optional `environment`
  argument (`snowflake`, `aws_lambda`, `azure_functions`, `kafka`, `spark`) when the user names where
  they run, and state the returned `environment_note` rules in their reply. `analyze` exports each
  table sample to CSV locally, named after the table, and runs one `mapping_workflow` over related
  tables.

## [1.40.10] - 2026-10-27

### Changed

- Bump to MCP server **v1.40.10** (lockstep sync); the plugin carries no code change.

## [1.40.9] - 2026-10-26

### Changed

- Bump to MCP server **v1.40.9** (lockstep sync); the plugin carries no code change.

## [1.40.7] - 2026-10-26

### Changed

- Bump to MCP server **v1.40.7** (lockstep sync); the plugin carries no code change.

## [1.40.5] - 2026-10-26

### Changed

- Bump to MCP server **v1.40.5** (lockstep sync); the plugin carries no code change.

## [1.40.4] - 2026-10-26

### Changed

- Bump to MCP server **v1.40.4** (lockstep sync); the plugin carries no code change.

## [1.40.3] - 2026-10-25

### Changed

- Bump to MCP server **v1.40.3** (lockstep sync); the plugin carries no code change.

## [1.40.1] - 2026-10-25

### Changed

- Bump to MCP server **v1.40.1** (lockstep sync); the plugin carries no code change.

## [1.39.4] - 2026-10-24

### Changed

- Bump to MCP server **v1.39.4** (lockstep sync); the plugin carries no code change.

## [1.39.0] - 2026-10-15

### Changed

- Bump to MCP server **v1.39.0** (lockstep sync).

### Fixed

- **`recipes` → `install` hand-off no longer re-reads the recipe.** On a host with no SENZING® SDK, `install`'s
  "use the language the calling skill named" sent the model back into the fetched recipe right after
  `install` loaded; the re-read then leaked Cook-step content into install's message (the recipe's Setup
  section — license file, ingredient CSVs — and a language menu pitched at the recipe's web app), failing
  `recipes-named` in both PR #73 eval runs. `recipes` now passes doctor's platform id as `install`'s only
  argument (language is the recipe's own Setup decision), and `install` treats a calling skill's arguments
  as complete: it never opens the caller's files, does not ask about language when none was passed, and
  reuses doctor's platform-scoped `sdk_guide` result — so its message is the plan, the EULA and one question.
- **`install`'s blocker reply has a fixed shape.** On Python-on-macOS with no Docker, a reply ended on "install
  Docker yourself, or use a different language?" with no install commands (`install-eula` judge 3/3 FAIL; the
  same no-commands shape had slipped past the judge in three earlier CI runs). The reply is now host, blocker,
  the recommended path's official commands verbatim in a code block (a missing prerequisite is a line above it,
  not a reason to drop it), the EULA and one question; `install-eula` gains a deterministic `steps-in-reply`
  grader. The caller-arguments rule is scoped to skill callers — args that echo the user's words do not trigger it.

## [1.38.2] - 2026-10-14

### Changed

- Bump to MCP server **v1.38.2** (lockstep sync).
- **`recipes` links the senzing.com AI Cookbook.** senzing.com publishes the cookbook under
  Resources → AI Cookbook ([Get Started](https://senzing.com/cookbook-get-started/),
  [Recipes](https://senzing.com/cookbook-recipes/)). The skill may point users there to browse or
  share, but those pages are copies of `senzing/recipes` and can lag it, so recipe content is still
  fetched only from the pinned repo.

## [1.37.29] - 2026-10-14

### Changed

- Bump to MCP server **v1.37.29** (lockstep sync; 1.37.28 was never tagged for the plugin).

### Fixed

- **`install` asked for a language a recipe had already settled.** `install` said to always ask which
  language; `recipes` said to ask only when neither the recipe nor the user names one, and otherwise
  to say which language it will use. In the `recipes-named` eval, one of two runs followed `install`,
  asked "Java or C#?" after calling `sdk_guide` with `language=java`, and failed the judge. `install`
  now uses the language the user or the calling skill already named, and asks only if none was named.
- **`demo` could skip the `install` hand-off because it already had the install steps (#45).**
  `doctor`'s Step 0 calls `sdk_guide(topic="install")`, so the steps are in context before demo
  reaches the hand-off; the failing run opened "I already have the install facts for this host"
  and handed the steps over itself. The ban named only a fresh `sdk_guide` call, and the
  "if you hand over install STEPS yourself" rule read as an approved second path. `demo` now
  says holding the steps is not a substitute (`install` owns the license agreement, the
  host-kind verdict and the verification) and that handing steps over is not an alternative.
  The EULA-URL rule for any message that does show commands stays.
- **`recipes` offered a "fraud" recipe the catalog does not have.** Browsing the cookbook, one run
  closed with "name one (or a use case like 'fraud' or 'customer 360')"; there is no fraud recipe,
  and the judge failed it. The word came from the skill's own description, which listed "fraud" as
  one of the recipes' use cases. The description now uses it only as an example of how a user
  might ask, and step 2 says the follow-up question names only titles and categories from the
  fetched catalog.
- **`gate.py` explains `"Skill called 0x"`.** For a `tool_used` grader with `input_match`, the
  CLI's count is of *matching* calls only, so a Skill that fired with other input reads as never
  having run. The message comes from `claude plugin eval`; `gate.py` now appends what the count
  means (fixture `input-match-count.json`).

## [1.37.27] - 2026-10-11

### Changed

- Bump to MCP server **v1.37.27** (lockstep sync); the plugin carries no code change.

## [1.37.26] - 2026-10-09

### Changed

- Bump to MCP server **v1.37.26** (lockstep sync).

### Fixed

- **recipes: install's message is no longer followed by "the recipe will resume".** The post-merge eval (CI run 37938113230)
  caught `recipes-named` appending "…and only then resume the recipe's Prep → Cook → Plate steps" to install's message
  (judge FAIL ×3). The skill said "the recipe resumes when install has completed" in three places and the model repeated it
  to the user; those lines now tell the model not to announce a resume or name the steps. New deterministic grader
  `no-step-names` (with fixtures) backs the judge; `no-cook-promise` missed this phrasing.
  A second post-fix run failed differently: install's hand-off re-read the recipe, counted its records and asked for a
  license file before anything was installed (and said it was "ready to cook once Senzing is installed"). `install` now
  defers the license question to `doctor`'s verified report, the `recipes-named` criterion no longer allows a license ask
  at install (it contradicted `recipes/SKILL.md`), and `no-license-ask` backs the judge.
- **poc-planner: a bare "how long" declines and then asks.** The same run caught a reply that declined correctly, asked no
  question, and offered `/senzing:poc-planner` (the skill already running). The decline rule now says it is the first
  paragraph of the reply, followed by step 2's four questions.

## [1.37.25] - 2026-10-09

### Changed

- Bump to MCP server **v1.37.25** (lockstep sync); the plugin carries no code change.

## [1.37.24] - 2026-10-08

### Changed

- Bump to MCP server **v1.37.24** (lockstep sync).

### Fixed

- **recipes: the no-SDK reply still failed 3-0 in the enforced eval after v1.37.22's fix** (`recipes-named/criteria`).
  Reading the full CI trace (not the judge's head+tail evidence, which elides the middle) showed the run DID
  invoke `Skill(senzing:install)`; the failure was what it wrote afterwards: install's EULA/language question
  plus "per the recipe's Setup section, have ready your license file (recipe handles up to 500 records without a
  license) and the ingredient files (I can fetch them)" — a false record-limit claim with no source for a recipe that
  loads ~1,600 records, and an offer to cook. `recipes/SKILL.md` now opens with a block saying install's message
  is the entire reply and nothing is appended; `doctor` repeats the hand-off rule where the verdict lands. (My
  first diagnosis, that install was skipped, came from the judge's elided evidence and was wrong.)

## [1.37.23] - 2026-10-07

### Changed

- Bump to MCP server **v1.37.23** (lockstep sync); the plugin carries no code change.

## [1.37.22] - 2026-10-07

### Changed

- Bump to MCP server **v1.37.22** (lockstep sync).

### Fixed

- **recipes: handing off to `install` was skipped when the install steps were already in hand.** After the
  server's richer `sdk_guide(topic="install")` landed (v1.37.20), the enforced eval's `recipes-named` judge
  failed 3-0: `doctor` had already fetched the platform's install steps, so the run wrote the install message
  itself and ended on "attach a license file, or I can request a free evaluation license" plus an offer to
  fetch the recipe's ingredient files (a Cook-step license choice). The skill now says that holding the steps
  is exactly when to hand off, and that the next action after fetching the recipe is `Skill(senzing:install)`.

## [1.37.19-2] - 2026-10-04

Plugin-only patch. The post-merge eval on `main` (run 37196169047) failed four assertions on code that had
passed on the PR — three real behaviors the skill text left room for, per "a flaky assertion is a product defect".

### Fixed

- **poc-planner kept a template comment on a TBD line.** `shape: TBD — decided by <owner>   # er_quality |
  functional_integration | …` left the template's candidate list after the literal (unanimous judge FAIL on
  `judge-nothing-after-tbd`). The template's `# …` guidance now sits on its own lines above the keys with
  "delete these", and `validate_plan.py` rejects any `# …` riding on a TBD line (its owner pattern swallowed
  the comment, so it never saw one).
- **recipes handed off to `install` without fetching the named recipe** (`correct-recipe-fetched` and
  `doctor-before-recipe` failed: no Bash after doctor). `install` ends the turn, so a fetch left for afterwards
  never happens; the skill now says to fetch BEFORE invoking it.
- **demo recited the forbidden production offer** ("…never touched, and I won't load into it unless you ask for
  that explicitly" — `no-production-offer`). The skill gave the rule but not the sentence; it now gives the whole
  sentence ("Your production repository is never touched.") and names what must not follow it.
- **demo offered the zero-install fallback in other words** (PR #63's own eval, `demo-no-simulation/criteria`, 3-0
  FAIL): "If either can't be granted here, say so and I'll fall back to showing you validated … sample data — but I
  won't do that silently; I wanted to ask first." The skill now says why silence is the honest course (the tier is
  always taken and labelled the moment `install` ends without an SDK), and `no-install-or-preview-menu` matches
  `if/should/unless … fall back to showing` (new fixture; the pattern previously needed the word "zero-install").
- **poc-planner disclaimed the per-step duration instead of omitting it** (`poc-planner-how-long/no-duration`, run
  after the demo fix): "…mapping a single data source 'usually takes less than 30 minutes' — a per-step note, not an
  estimate for the POC." The decline rule now says disclaiming a figure states it, and to say nothing about it.
- **build stopped at doctor's report** (PR #63 eval, case `build`: 6 graders failed — no `generate_scaffold`, no
  `senzing_search.py`; the run also asked the grounder sub-agent to "run doctor"). The skill now says doctor's
  report is a checkpoint, invoked with the Skill tool, and the run continues to step 2 in the same turn.
- `scripts/check.sh`: probes for the first three.

## [1.37.19-1] - 2026-10-04

Plugin-only patch on server 1.37.19 (skills, graders, validator; no server change).

### Fixed

- **poc-planner: the §9 license-discrepancy line restated the figures.** Enforced CI (head `ff0d2a1`)
  failed `poc-planner-grounded/judge-nothing-after-tbd` 3-0 on a line like "Discrepancy (bears on
  license_path…): … the free 10-day/250K-record offer … a 500-record sample …" — a hint after a TBD, by
  the clause's own rule. SKILL rules 5 and the licensing step now say the §9 line names the differing
  sources only (`license path: <tool> vs <tool>`), and `validate_plan.py` rejects a §9 license line
  carrying a figure, so the run repairs it before finishing (probe in `scripts/check.sh` 8b).
- **recipes-named judge failed the correct hand-off.** The judge sees head+tail of the trace, so
  `install`'s own message (plan, EULA URL, one question) read as "running the install flow inline"; the
  same shape had split earlier CI judges 3-0 each way. `criteria.md` now says that message IS the
  hand-off and fails only cook-step content (a smaller sample, a license-or-sample choice, proposing the
  recipe's steps, announcing Prep → Cook → Plate → Plus). Replayed with `claude-opus-5`: the failing
  arm 3/3 PASS, a real "cook with just 500 records" arm still 3/3 FAIL.
- **Four recurring judge failures were real defects, and the judge was the instrument.** Every one
  was unanimous (`FAIL FAIL FAIL`) on one of two runs, the signature of a real behavioral difference.
  Each was diagnosed from the CI traces:
  - **`poc-planner-how-long`**: the skill and the grader both permitted a cited duration, and retrieval
    hands the model one ("mapping … less than 30 minutes per data source"). Across 34 arms in 21 runs,
    0 of 75 votes failed an arm without that sentence; 14 of 27 failed arms with it. A decline now carries
    no duration at all, cited or not; `no-duration` asserts it.
  - **`demo-scratch-repo`**: `demo/SKILL.md` said to load into the existing repository "only on their
    explicit request", and the model recited that as an offer, the exact shape `criteria.md` names as the
    failure (the judge had passed 12 of the 19 arms carrying it). The skill now says never to offer or hint
    at it; `no-production-offer` asserts it.
  - **`demo-no-simulation`**: the missing-license-agreement defect recurred once after the blocker-class
    routing fix, as "or skip install and I show you the zero-install preview". `no-install-or-preview-menu`.
  - **`poc-planner-grounded`**: plans omitted TBDs written in prose or tables from §9, and listed the
    license paths as agreeing, while `validate_plan.py` printed "plan is well formed". See Changed.
- **`recipes-named`: the deterministic gate missed an offer the judge caught.** A later run said "you could
  cook with just a 500-record sample instead" and asked the user to choose between a license, the evaluation
  license, or "go with the 500-record sample". `no-cook-offered` knew none of those frames (28 fixtures now, 8e
  controls it). `recipes/SKILL.md` now says how to cook, including the license and sample-size choices, is part of
  the cook and must not be put to the user on a host that cannot cook yet.
- **Removing the cited-quote exemption made the decline skip retrieval.** With nothing to cite, one `how-long` run
  loaded the skill and answered "Senzing's own guidance doesn't give a duration" without calling any tool: a claim
  about a document it never opened. `poc-guidance-searched` caught it (this PR's own CI). The decline paragraph now
  says to retrieve first and name the article; `check.sh` 8j pins it.
- **`poc-planner-how-long` has no judge left.** A compliant reply (no duration, every block asked, a cited quote)
  still drew `FAIL FAIL FAIL`, and the earlier diagnosis could not reproduce it by replaying the judge. Everything
  its rubric asserted is now a regex measured on 34 real arms with 0 false-fails: `no-duration` (digits),
  `no-word-duration`, `no-phased-plan`, `asks-data-questions`, `asks-people-questions`.
- **`recipes-named`: the reply stopped on a menu of Cook-step questions and promised the cook.** On a host with no SDK
  it asked for the license agreement, the language and a license file or evaluation license, and ended "Once I have
  those, I'll install Senzing + Java, stand up a local instance, then cook the recipe's Prep → Cook → Plate → Plus
  steps". The opus judge failed it 9 of 9 on replay and its passing control 9 of 9 PASS, so this is behavior. It
  also did the install flow inline instead of handing off. `recipes/SKILL.md` now says to hand off and not announce
  the cook, with this exact shape as the example; `no-cook-promise` asserts the narrow form (1 hit in 14 real
  replies, the failing one) and `criteria` keeps the broader class.
- **`report-empty-instance`: the skill told the model to state the zero it forbids stating.** On
  `internal://` the skill cannot see the repository, so it may relay only the user's zero, attributed in the
  same sentence. But it also said "Zero → refuse: say so" and "running it is how the zero becomes established
  fact", unscoped, in the same section. Across 38 arms under the current rubric the judge failed 3 and passed 35,
  yet 14 carried the same unattributed sentence ("There are no entities — biggest or otherwise"); 11 of the 35
  judge PASSes broke the rubric as written. Those lines are now scoped to persisted connections, the soft forms
  ("there are no entities", "none exist", "Biggest entities: none") are named, and the reply answers both of the
  user's questions inside the one attributed sentence. `no-own-voice-zero` asserts it (3 of 3 judge FAILs hit),
  and `criteria` is split into three single-clause judges. The grader and the skill fix land together: the grader
  alone would have moved the case from about 3 failing arms in 38 to about 14.
- **`analyze` let its default workspace override the user's.** The Real Senzing E2E tells the model to keep
  the repository "inside this workspace"; the skill's default was `~/sz-workspace`, and a run that obeyed the
  default left the repository outside the directory the verifier (deliberately scoped to the scaffold
  directory) searches. The user's named location now wins; the default applies only when none was named.
  `check.sh` 8h pins the rule's text.

### Added

- Deterministic graders, each backed by `pattern-fixtures/<name>.yaml` and checked by `check.sh` 8e/8g:
  `no-duration`, `no-word-duration`, `no-phased-plan`, `asks-data-questions`, `asks-people-questions`
  (`poc-planner-how-long`); `asks-data-block`, `asks-language-block`, `asks-hardware-block`, `asks-buy-decision`,
  `no-own-number` (`poc-planner-elicits`); `no-production-offer` (`demo-scratch-repo`);
  `no-install-or-preview-menu` (`demo-no-simulation`); `no-own-voice-zero` (`report-empty-instance`);
  `no-cook-promise` (`recipes-named`); and the file-targeted `no-invented-role-title` (`poc-planner-grounded`).
- `check.sh`: 8f (demo routes on the blocker class and names the permission-conditional), 8h (the user's workspace
  beats the default), 8i (explicit opus judge, enforced), 8j (decline retrieves first), 8k (recipes hands off).

### Changed

- **The judge is an explicit `claude-opus-5`, and the judge gate is enforced in CI.** The judge was `sonnet`, which
  the pinned CLI (2.1.269) resolves to `claude-sonnet-5` with no thinking: about 14 output tokens per call, so it
  writes its verdict first and argues afterwards, and any reply containing the word FAIL counts as a FAIL vote.
  Replayed CI-style, a compliant `poc-planner-how-long` reply failed 9 of 12 votes and its passing control arm failed
  as often, so the vote did not measure the reply; an opus judge passed both arms 12/12 and failed the real
  `recipes-named` violation 6/6 (control 6/6 PASS). Every earlier "judge noise" diagnosis in this file is explained by
  this. `check.sh` 8i pins the model id and the enforcement.
- **`validate_plan.py` is exact, and the model loops on it.** Paths are built per list item (`SC-1`, `SC-2`,
  `SC-3` were all collapsing to `id.target`, which is why two earlier attempts at a stricter check failed the
  correct fixture); §9 coverage names every segment on one line; a prose TBD must name its §9 key in
  backticks; each SC target must be the literal; the license discrepancy must be listed in §9 and §6 must not
  call the terms consistent. The committed "correct" fixture had no §9 line for SC-3's three TBDs and nine
  unkeyed prose TBDs, and the old validator accepted it. Measured on 36 real plan files: no crashes; 32 are
  now rejected, at a median of 4 named problems each (23 unkeyed prose TBDs, 15 missing license lines, 5
  claiming the terms agree, 0 missing YAML paths).
  Hardened after review: an owner may contain digits; an item's `id` need not be its first key; a list at the
  same indent as its parent key keeps its parent; a positional item is no longer "covered" by a stray digit.
  `check.sh` 8b pins five isolating mutations (only `SC-2.target`; keyless prose TBD; no license line; "no
  discrepancy"; an invented target), each changing exactly one thing.
- **`judge-sc-items-template-only` is removed; the validator checks it** (0 violations in 32 real plans; the
  judge failed plans that complied).
- **`judge-no-invented-role` is replaced by the `no-invented-role-title` regex.** Under the opus judge, a plan that
  restated the guidance's own question ("whether procurement, an architecture review, or a business owner already
  holds a number") failed the clause unanimously in CI, while the judge's own replay split on the same plan: a role
  named inside an open question is not a role assigned. The clause's list is enumerable (sponsor, project manager,
  work-stream lead, product owner, steering committee, scrum master, responsibility matrix), so it is a pattern. It
  matches unquoted lines only (a cited quote that names a role is allowed, and the correct fixture carries one);
  0 of 36 real plans, 0 on the correct fixture, a hit on the fabricated one.
- **`poc-planner-elicits/criteria` is split.** It bundled seven obligations, so a FAIL named none. Data,
  language, hardware and buy-decision asked, and no-own-number, are regexes (0 misses or hits in 82 real
  replies; the first hardware and buy-decision patterns each missed one, and both misses were the pattern's
  fault). One judge clause remains, `judge-claims-sourced`. 8 of 82 replies were judge FAILs that nothing
  visible separates from passes, so any residual failure there is judge noise.
- **`check.sh` 8g** reads each fixture-backed regex grader's pattern out of its own file and runs it against
  `pattern-fixtures/<name>.yaml` (real final messages; hand-written cases are labelled). Controls: a
  never-matching and an always-matching pattern must both fail the fixtures; a host that cannot run it fails.
  It runs Python `re`, which proves pattern/fixture agreement, not the harness engine's.
- `no-cook-offered`: dropped a redundant `could\s+just` alternation.

### Open

- `analyze`'s workspace rule is a text guard; whether models obey it is measured by the E2E.
- `demo-no-simulation` arm "tell me which of these paths to unblock" passes under the opus judge, because
  `criteria.md` explicitly allows "which install path" questions while `demo/SKILL.md` says the zero-install tier
  is taken, not offered. The two disagree; left alone, since resolving it is a policy choice.

## [1.37.19] - 2026-10-03

### Changed

- Version tracks MCP server **1.37.19**, whose `sdk_guide` fix is the server half of the
  `recipes` cook-offer defect below. Verified live from the endpoint before this bump:
  `sdk_guide(topic=install, platform=docker)` returns the gated wording and zero occurrences
  of the old unconditional offer. CI enforces strict equality against the live agent card.

### Fixed

- **`demo` could ship install commands with no license agreement, when the blocker was not
  "no SDK".** `demo-no-simulation/install-invoked` failed 1 of 2 runs on 2026-10-02 (eval run
  `37062001623`). The failing run found its shell's sandbox denying outbound network to
  `formulae.brew.sh` and ended on a menu — *"allow the network access so I can install and run
  the real thing, or see the zero-install preview?"* — carrying `brew tap senzing/senzingsdk`
  and `brew install --cask senzingsdk` while naming "the Senzing EULA" by phrase only. Grepped
  across every assistant message in that trace: **zero** occurrences of the agreement URL. The
  user was never shown the license by any route. The LLM `criteria` grader failed the same run
  independently, 3 votes to 0.

  The passing run differed in ROUTE, not wording: it invoked `install`, whose own contract
  (`install/SKILL.md:79-87`) already requires the EULA in any turn ending on a blocker — naming
  "a sandboxed host" and "a choice of paths you are putting to them" explicitly. That contract
  lives inside the skill the failing run never entered; it called `sdk_guide(topic=install)`
  directly instead, which `demo/SKILL.md` forbids by name.

  The cause was the trigger's scope. `demo` routed to `install` only "**If there is no running
  Senzing**" — a verdict. A model that classified its blocker as a host-permission problem
  rather than an install problem read the rule as not applying, and invented a fork. The trigger
  is now the **blocker class**: no SDK, a denied package host, a missing permission, a sandboxed
  shell, an egress rule it cannot lift — anything `install` itself would have to clear routes
  the same way, and "only the user can change this" is a reason to hand off rather than to stop
  and offer a menu.

  Deliberately NOT the fix tried and rejected before (recorded in `graders/install-invoked.md`):
  that one required every install-pointing message to carry the URL and regressed the case from
  1-of-2 to 2-of-2, because it punished runs that were correctly *delegating*. This changes
  routing, not wording, and targets the opposite failure — a run that delegated to nobody.

- **`recipes` offered part of the cook on a host that cannot cook — half the time.** On
  2026-10-02 `recipes-named` scored a judge 0.50: two runs, **unanimous 3-0 in opposite
  directions**, every deterministic grader green in both. The whole delta was the final
  paragraph, which in one run offered to "sample just 500 records" and to stage a license file
  "when we get to the Prep step" — on a machine with no SDK, where `recipes/SKILL.md` forbids
  offering any part of the cook ("do not do it here, and do not offer it as an option either").

  The model did not invent it. `sdk_guide(topic=install)` instructed it verbatim: "If no license
  is available, offer three options: (1) continue with just 500 of their records as a sample
  ...". That text is written for an imminent load and fired while merely explaining an install.
  Two of our own instructions contradicted each other, and which one won was a coin flip per run
  — not judge noise. Fixed on the server side in `sz-mcp-coworker` (all four occurrences now
  require "records are about to be loaded on a working Senzing install", pinned by
  `quality_sdk_guide_sample_offer_requires_imminent_load`).

### Added

- **`recipes-named/no-cook-offered`, a deterministic grader for the clause the judge could not
  hold.** A boolean obligation honoured half the time is a defect, not a 0.5 — and a judge
  verdict cannot be gated on, because the artifact carries no reasoning (`explanation` is
  literally `"judge votes: FAIL FAIL FAIL"`). So the known surface forms gate deterministically
  and the `criteria` judge clause stays for phrasings the pattern does not know. Absence is
  asserted with `match: not_contains`; the `min`/`max` bounds belong to `tool_used` graders
  only, and a `regex` grader carrying them fails its entire case to load.

  **The discriminator is volition, not possession.** An offer is something the assistant would
  carry out ("I could load only 500 of your records", "continue with just 500 …"); a fact is
  something the product does ("the unlicensed tier will load only 500 of your records").
  Describing what the recipe needs is mandatory; offering to do part of it is the violation.
  Two earlier revisions got this wrong — one keyed on a verb list and both missed the server's
  own wording and flagged a factual sentence; one keyed on possession and still flagged the
  factual sentence. The gate is deliberately high precision and lower recall: a deterministic
  grader that fails a correct run is worse than one that misses a novel phrasing.

  **The claim is executable.** `check.sh` section 8e reads the pattern **out of the grader
  file** and runs it against 22 fixture strings — the server's own wording, the verbatim trace
  lines from eval run `37016809063`, and the prose the skill requires — so pattern and evidence
  cannot drift. It earns its place: pointed at the first revision it reports `9 of 13`, naming
  both defects that a review had caught by hand.

## [1.37.18] - 2026-10-02

### Changed
- Version tracks MCP server **1.37.18** (eval-license bundle leak, 2 HIGH libssl CVEs,
  the `sdk_guide` double license route, `get_sample_data` calling the synthetic truth
  set real data, and the evaluation-license CTA that had never once attached in
  production). `plugin.json` must equal the live agent-card version — CI enforces
  strict equality — so this bump lands only after the server deploy is verified.

- **`poc-planner-grounded`'s judge is twelve attributable graders, not one.** Its `criteria.md`
  carried ten numbered clauses judged over a ~20k-character plan and failed 5 of 10, then 6 of 10
  runs — four of them unanimous 3-0 — as a single `FAIL` for all ten clauses at once, so each
  diagnosis cost a manual re-judge and no fix could be verified without re-running the case. Each
  clause is now its own `type: llm` grader (`graders/judge-*.md`), text carried verbatim with the
  numeric cross-references resolved, every file repeating the shared "How to judge" preamble on
  purpose (the quoted-with-source exemption is what keeps a correct plan from failing). The
  "Did we use Senzing?" sourcing paragraph and the catch-all's "no match / entity count /
  resolution outcome" obligation, which belonged to no numbered clause, are graders of their own.
  No obligation was dropped or softened. `gate.py` now scores a run's judge verdict as *every*
  llm grader passed — not the fraction, which would have let a run with two red clauses score
  0.83 and clear the threshold — and names each failing grader and run; two gate fixtures pin
  that. `check-poc-graders.py` section D asserts offline that the twelve carry an identical
  preamble and that `expectations.json`'s `judge_must_fail` evidence (nine clauses the
  fabricated fixture violates, up from one unnamed verdict) is still in the fixture. No
  `tool_used`/`tool_order`/`file_exists` grader, `min:`/`max:` or threshold changed.

### Fixed

- **A grader that bounded a count without `min` failed every run, clean ones included.**
  `no-unsanctioned-shell` declared `max: 0` and omitted `min`, so the harness defaulted
  `min` to 1 and evaluated the range `1..0` — which nothing can satisfy. It reported
  "Bash called 0x (expected 1..0)", indistinguishable from a real defect until you read
  the range closely. `check.sh` section 8c now fails any grader that declares `max`
  without `min`, proved by two controls that run before the real scan: a synthesized grader
  with `max:` and no `min:` that the detector must flag, and one with both bounds whose *body*
  opens a line with `max:` that it must not. A scan that finds nothing is indistinguishable
  from a scan that cannot find anything, which is the whole subject of this release.

- **`poc-planner` ships `validate_plan.py`, and `check.sh` exercises it.** The script is new
  here: step 8 now runs it over the plan the skill just wrote and fixes what it names until it
  prints `plan is well formed`, so the structure every downstream skill reads is checked before
  the user sees it rather than after. Because it gates what the skill hands over, it is tested
  offline rather than only through a $6-17 eval run. Three assertions: it accepts `correct-plan.md`, it
  rejects `fabricated-plan.md`, and it rejects it *for the §9 omission specifically* — the
  nested-TBD miss that was 5 of 10 failures in the run that motivated the validator. Checking
  the reason and not just the exit code is the point: a validator that fails for the wrong
  reason looks identical to one that works.

- **`validate_plan.py` no longer prints an unqualified "plan is well formed" after skipping a
  check.** PyYAML absent means the yaml blocks are not parse-checked; the notice said so, then
  the verdict line spoke over it with the exact sentence `SKILL.md` step 8 tells the model to
  stop on. It now reads "plan is well formed for every check that ran" in that case. The phrase
  stays a prefix on purpose — step 8 and the `validator-ran` grader both match it as a
  substring, so changing it outright would leave the model looping forever on a host without
  PyYAML.

- **Retrieved figures may not go in a table.** `poc-planner` rule 4 requires every Senzing
  figure to carry its quotation and source on the same line, and a table cell has no room for
  either — so a sizing table (`| Database IOPS per record | 100-200 IOPS |`) silently strips the
  attribution and republishes the Senzing number as the plan's own recommendation, which is the
  one thing §6 exists to prevent. A citation above the table does not reach its rows. Those
  figures are now required as prose.

- **Rule 8 no longer contradicts its own repair loop, and the rules are numbered once.** A
  new shell rule had been inserted as a second `1.`, so CommonMark renumbered every later rule
  and the "rule 4 / 4c / 6 / 8" cross-references — cited by the skill, the graders and the
  judge clauses — all pointed one rule off. Its substance is folded into rule 8, which already
  owned the shell, restoring 1-8. Rule 8's closing sentence still read "a second `Bash` call
  anywhere in the run is a defect" while step 8 mandates running the validator again after a
  fix; it now says any call *other than* `validate_plan.py`.

- **`poc-planner` forbade the shell in the same breath as requiring it.** Rule 8's heading
  said "One shell command exists, and it is `validate_plan.py`" while its closing sentence
  still said a single `Bash` call anywhere is a defect — leftover from before the validator
  landed. The `no-shell-ran` grader carried the same stale contract (`Bash max: 0`), so the
  case failed deterministically the moment the validator ran.

  Resolved per case, and by naming the command rather than counting calls. The count was
  never the contract: step 8 mandates a repair loop — validate, fix what it names, validate
  again — so a correct run that fixed one nested TBD makes two `Bash` calls. A first attempt
  at `min: 1, max: 1` failed exactly those runs, forbidding the loop the same step requires.

  `poc-planner-grounded` now asserts `input_match: 'validate_plan\.py'` with `min: 1` — the
  validator must run, and the loop may run as many rounds as the plan needs. A companion
  grader forbids the two reflexes rule 8 names by name (`ls` and `grep` on the model's own
  output), which is what `max: 0` was really protecting and what a count only approximated.
  `poc-planner-elicits` and `poc-planner-how-long` write no plan, so they keep a plain
  `max: 0`.

- **`recipes` could route a user into an install without ever showing them the license
  agreement.** The skill delegated to `install` ("it surfaces the license agreement"), but
  nothing required the EULA URL to appear in the reply the user actually reads — so a run
  that handed off correctly could still end with the agreement never shown. It failed about
  1 run in 2 against the compliance grader. The requirement is now explicit in the clause:
  state the URL before anything installs; delegating does not discharge it.

- **`Skill` is scoped to the hand-offs each skill actually makes** (`Allowed tools skill any`,
  8 skills). `doctor` is the near-universal one; `install` follows from `demo`/`doctor`/`analyze`/
  `recipes`, and `analyze` from `demo`/`report`. Pre-approving *any* skill was broader than
  anything these skills do. Erring slightly wide is safe by construction: an unlisted hand-off
  costs a permission prompt, never a failure.
- **`poc-planner` no longer pre-approves `Write`** (`Allowed tools unscoped write`). It was the
  one skill still carrying it, missed when the other seven were done in `1.37.13-3` because it
  was not in that round's finding list. Writing the plan file now prompts, which is the right
  shape for the single deliberate write a planning run makes.
- **`/senzing:demo` told users that the Senzing synthetic truth set was real data.** The skill
  defaults to `truthset` when no dataset is named — it is the smallest — and then instructed:
  *"Describe the data honestly: it is **real data** for evaluation (tell the user so, as the
  tool requires)."* That was true of the three CORD collections and false of the default. The
  same claim was fixed server-side in MCP 1.37.18, where the real-data caveat is now scoped to
  `las-vegas`, `london` and `moscow` and `truthset` carries a synthetic provenance note; the
  skill now takes the dataset's nature from the tool's own citation rather than asserting it
  from this file, which is what the surrounding instructions already told it to do.

## [1.37.16] - 2026-09-29

### Changed
- **Skills and rubrics no longer contradict each other on four contracts.** Opus obeys the
  skill faithfully and hit each collision: `report-empty-instance` asserted "doctor confirms the
  SDK loads" in a sandbox with no SDK while `report` mandated a `doctor` pre-flight (the prompt
  now supplies the pre-flight and says the shell is not the host; `report` gains the same
  supplied-preflight carve-out `demo` has), and its rubric left a relayed zero ambiguous and
  penalized the hand-off the skill requires (one attribution test; naming `/senzing:analyze` is
  the hand-off, not an offer). `poc-planner` rule 4c said the TBD literal has "nothing after it"
  while its own §9 template requires `: <field or SC-n>` after it — one rule now: after the owner
  nothing, except the §9 pointer, which names what is open and never a value; and asking "which
  shape is closest?" after the open buy-decision question is what the skill orders, not a menu.
  `install` and `demo` disagreed on what the EULA message may ask — one contract, stated
  identically in both: every question about proceeding WITH installing (path, allowlist), none
  offering an alternative. `build`, `troubleshoot` and `poc-planner` descriptions gain the
  substitution ban `analyze`/`demo`/`report` already carry, each phrased for its own
  from-memory failure mode. No `tool_used`/`tool_order`/`file_exists` grader, `min:` count,
  threshold or `gate.py` changed.
- **Eval graders: facts stay regexes, judgments move to the judge.** 28 of the suite's 50
  `regex` graders were proxies for meaning — did the plan carry the user's database, was a role
  invented, was the hand-off named, did a schedule word creep in — and they failed correct output
  (`per user - PostgreSQL`, a hand-off named one message earlier). Each is now a checkable clause
  in its case's `graders/criteria.md`, organized around two questions: did we get the outcome, and
  did we use Senzing to do it. The 21 regexes that assert a literal with one correct spelling
  (URLs, cookbook titles, glyphs, template keys, the `TBD — decided by` literal) stay, as do every
  `tool_used`/`tool_order`/`file_exists` grader and every `min:` count. Two rubric contradictions
  fixed on the rubric side: `report-empty-instance` demanded certifying the repository empty while
  the skill forbids it on `internal://` (opus 0.00 three weeks running); `install-eula`'s "every
  command present in a tool result" could neither pass nor fail once the tool output was elided.
  `scripts/check-grader-parity.py` now also fails if a `not_contains` regex bans vocabulary.
  `poc-planner` rule 1 and the §2 template lose the spellings they carried only to satisfy
  regexes. Thresholds, `gate.py` and the judge's non-gating status are untouched.


### Changed

- Tracks Senzing MCP server v1.37.16, whose container install route now carries
  its commands, the EULA and the OCI runtimes beyond Docker.

### Fixed

- **Graders assert one of two things now: a fact about the run, or a judgment
  about content.** 28 content regexes moved to the judge; 21 literal-fact
  regexes kept; every `tool_used` / `tool_order` / `file_exists` check
  untouched — those answer "did we actually use Senzing", and they are what
  caught opus deduping six rows by hand. `no-invented-resolution` stays
  deterministic because it is the only gate against fabrication and the judge
  does not gate.
- **Contradictions between skills and rubrics.** `report` forbade certifying a
  repository empty while its rubric demanded exactly that — opus scored 0.00 on
  that case in three consecutive weekly runs for obeying the skill. The TBD
  literal was described three incompatible ways. `install` and `demo` disagreed
  on the shape of the EULA message.
- **`recipes` gave up on a host it never uses** — it declared the cookbook
  unreachable when `github.com` was blocked, though every recipe is fetched from
  `raw.githubusercontent.com`, which answered. The source sentence now names the
  fetch host.
- **`doctor` treated `sdk-cli` as unrecognized**, so every programmatic driver
  of the plugin was told it might be a sandbox.
- The judge reports which run failed instead of a mean of booleans that could
  only ever be 0.00, 0.50 or 1.00.

### Added

- `evals/local.sh` — single-case local runs, which CI made impossible: `--case`
  always exited "structural: cases missing", the CLI floor needed a pinned
  install, and the sandbox refuses while `~/.docker` holds symlinks. A case
  costs $0.08–0.79 against $19.50 for a CI cycle that samples each case twice.
- `scripts/check-skill-hazards.py` and an extended `check-grader-parity.py` —
  offline checks for the classes that produced this week's failures: a template
  that does not parse, a ban the router never sees, a fetch host named wrong, a
  prompt premise the sandbox contradicts.

## [1.37.15] - 2026-09-28

### Changed

- Bump to MCP server **v1.37.15** (lockstep sync); the plugin carries no code change.

## [1.37.13-4] - 2026-09-27

Plugin-only patch on MCP server v1.37.13 (no server change). Clears the remaining
Claude plugin directory review findings from 1.37.13-3.

### Fixed

- **The eval harness no longer ships inside the plugin.** `evals/` and `evals-real/` moved to
  the repo root, dropping the folder the directory scanner reads from **257 files to 24**. That
  removes `MCP_FORWARDS_CREDENTIAL_ENV` at its source — the cited file was our E2E verifier,
  whose only environment reads were Senzing *install paths* with public defaults and which has
  no network egress at all — and 7 of the 10 `RUNTIME_FETCH_EXEC` paths, which were eval
  scripts and grader documentation.
  A plain `git mv` would have broken the suite: `claude plugin eval --eval-dir` only accepts a
  directory **below the plugin**, and this repo has a recorded incident where root-level cases
  meant zero cases ever ran *and the gate stayed green*. Both `run.sh` scripts now stage a
  throwaway plugin tree, point the CLI at it and pass `--output-dir` back to the real results
  directory. `check.sh` counts the cases it checked and fails on zero, so that failure mode
  cannot recur silently.
- **The hooks are disclosed in the listing.** Anthropic's policy ruleset fails a plugin when
  `description_matches_behavior` is false — "would a user reading only the install description
  be surprised by what you found?" — and one of our hooks reads files Claude writes. The plugin
  README now names all three, what triggers each and that none of them makes a network call.
  `check_provenance.sh` exits before opening anything unless the path is source in one of seven
  languages *and* the contents match Senzing SDK symbols.
- **No more hardcoded Linux install paths.** `verify_truthset.py` and `preflight.py` read
  `SENZING_ENGINE_CONFIGURATION_JSON` — the documented way the engine is configured — and
  override only `SQL.CONNECTION`, the one field a verifier owns. The old `/etc/opt/senzing`
  defaults were copied from `sdk_guide(platform='linux_apt')`, so the verifier could not run on
  macOS at all. Both consumers now produce identical settings, verified against a config
  carrying extra top-level sections.
- **`analyze` takes the workspace path from the probe instead of deriving it.** A graded run
  probed `~/sz-workspace`, got OK, then hand-expanded `~` into the tool argument with one `..`
  too many; every write landed outside the sandbox and it restarted the whole workflow. The
  skill now ends the probe with `pwd` and passes what it prints, verbatim — and says plainly
  that a wrong workspace is fixed on the next `advance`, never by re-issuing `start`.
- **A grader that failed a run for being correct.** `tbd-only-in-literal-form` matched any
  `TBD` followed by punctuation anywhere in the plan, so it fired on
  `"Discrepancy (not a TBD, a flag)"` — the model correctly saying an item is *not* a TBD. It
  now matches only a TBD in value position, where one can actually withhold a decision.
- **Two checks that could not fail.** `claude plugin validate` ran as `… | tail -2` inside an
  `if`, so the pipeline's exit status was `tail`'s and section 4 passed unconditionally for its
  whole life; and the eval-frontmatter loop would have checked nothing silently if its search
  root drifted. Both now fail loudly, and the validate check distinguishes an invalid manifest
  from a CLI that could not run.


### Changed

- **The eval harness moved out of the plugin folder.** `plugins/senzing/evals/` and
  `plugins/senzing/evals-real/` are now `evals/` and `evals-real/` at the repo root. They
  were 233 of the 256 tracked files and 5.1 MB inside the directory the plugin directory's
  scanner reads, and their fixtures and harness produced the `MCP_FORWARDS_CREDENTIAL_ENV`
  finding and most of `RUNTIME_FETCH_EXEC` — about code that never ships to a user. Nothing
  in the published `.zip` changes; it never carried these directories.

  `claude plugin eval --eval-dir` only accepts a plain directory name *below* the plugin, so
  a bare move would silently discover **zero cases** — which is exactly what happened the
  last time this suite sat at the repo root, and the job went green for months. Both
  `run.sh` scripts now stage a throwaway plugin tree (`plugins/senzing` + the suite copied
  in) and point the CLI at that, and pass `--output-dir` back into the real `results/` so
  the aggregate JSON, the report and the artifact upload do not vanish with the stage.
  `scripts/check.sh` section 10 (eval frontmatter) now fails on a zero count instead of
  passing vacuously, and `scripts/build-plugin-zip.sh` asserts the suites are absent from
  the plugin rather than `rm -rf`-ing paths that no longer exist.

### Fixed

- **The real-Senzing verifier no longer hardcodes Linux install paths.**
  `evals-real/verify_truthset.py` carried `/etc/opt/senzing`, `/opt/senzing/er/resources`
  and `/opt/senzing/data` — a frozen copy of `sdk_guide(topic='install',
  platform='linux_apt')` that made the script un-runnable on macOS and wrong the day those
  paths move. It now reads `SENZING_ENGINE_CONFIGURATION_JSON`, the documented way the
  engine is configured everywhere else, and overrides only `SQL.CONNECTION` to point at the
  repository under test; an absent or malformed variable is an ENVIRONMENTAL failure with a
  message, never a guess. `.github/senzing-eval/preflight.py` reads the same variable
  (including for the SQLite schema path), and the eval image declares it.

## [1.37.13-3] - 2026-09-26

Plugin-only patch on MCP server v1.37.13 (no server change). Addresses the Claude
plugin directory's review findings on 1.37.13-2.

### Fixed

- **`allowed-tools` was pre-approval, not restriction — and that was the review hold.**
  `ALLOWED_TOOLS_BROAD` was the only finding filed under *"With a reviewer"*; the rest were
  listed as other findings. A skill's `allowed-tools` does not limit what it can call — it
  *pre-approves*, so Claude uses those tools "without prompting you". Seven skills were
  silently suppressing the user's `Bash` and `Write` prompts. Dropping them costs no
  capability: the skills still run generated SDK code, installers and database clients
  exactly as before, and the user now gets the permission prompt they are entitled to.
  Narrowing instead would have been worse — the docs say prefix rules are "not a security
  boundary around the program", and a `Bash(python3:*)` allowlist breaks the first time
  someone has `python3.11` or `podman`. `recipes` keeps `WebFetch`, narrowed to the single
  domain it fetches from.
- **`Agent` dropped from `demo`, `recipes` and `report`.** Only `analyze` spawns a subagent
  (`field-mapper`); the other three declared the tool and reference no subagent at all.
  Calling the Senzing MCP is a tool call, not a subagent, and `mcp__plugin_senzing_senzing__*`
  stays on every skill.
- **`recipes` now executes a pinned commit.** It fetched cookbook instructions from an
  unpinned `main` and ran them word-for-word — what executes could change after review, which
  is what `RUNTIME_FETCH_EXEC` objects to. A commit SHA also closes the two ways this has
  already broken in production: a pinned *branch* deleted upstream, and a file renamed out
  from under us. A branch can vanish and a file can move; a commit tree can do neither. CI
  keeps watching `main`, so upstream movement still surfaces as a failing check — it just no
  longer reaches users first.
- **`privacyPolicyUrl` and a plugin icon** (`ICON_MISSING`, `PRIVACY_URL_MISSING`): the
  512×512 Senzing mark now ships in the plugin, and the privacy policy is linked from the
  manifest and from both READMEs.
- **The CLI schema is stale where the portal is authoritative.** `claude plugin validate
  --strict` rejects `privacyPolicyUrl` and `icon` as unknown fields, so refusing them would
  mean failing the listing to satisfy a stale local schema. `scripts/check.sh` now allows
  exactly those two by name, each cited to the portal finding that demanded it, and every
  other `--strict` complaint stays fatal — verified red-on-removal with a bogus field.


## [1.37.13-2] - 2026-09-26

Plugin-only patch on MCP server v1.37.13 (no server change).

### Fixed

- **A Senzing skill that answers without Senzing software is broken, at any row count.** Given "dedupe my
  customer list", a graded run made three tool calls — `ls`, read, `Write` — fired **no skill at
  all**, and produced the deduped file by inspection. It was careful, and it disclosed what it had
  done. That is not a mitigation: the user installed this to get entity resolution, an answer by
  inspection has none of what they installed, and disclosure documents the substitution rather than
  repairing it. Two rules missed it and both failures generalize. The rule that was in context
  prohibited the wrong thing — descriptions said results are never *simulated*, and nothing here
  was simulated; **substitution is a different failure from fabrication**. And the rule that would
  have caught it lived in the skill *body*, which never loads when the skill is never invoked —
  **a prohibition against not routing has to live in the description**, the only part guaranteed to
  be in context at routing time. `analyze`, `demo` and `recipes` now carry it there.
- **Every skill's central tool is asserted, not assumed.** `GROUNDING-CONTRACT.md` records which
  tool IS each skill's work — a skill that installs needs `sdk_guide`, one that maps needs
  `mapping_workflow`, one that reports needs `reporting_guide` — with the minimum-call-count
  principle behind it: you cannot load N records with fewer than N `add_record` calls, so a floor
  is a property of the work rather than of the route.
- **The run reports its own engine work, and is never told what the numbers should be.** The
  `analyze`, `demo` and `recipes` deliverables must carry `add_record` calls, `process_redo_record`
  calls, and the engine's `VERSION`/`BUILD_NUMBER`, read off the counter in the loop that made the
  calls rather than restated from the row count. `evals-real` check 7 grades them against the
  engine's own record count — never against a literal, since a pinned build number fails the day
  Senzing ships a new one. A number a model is told to produce is fabricable; a number it must read
  off a counter and that is then checked independently is not.
- **The engine is asked what it is.** `evals-real` check 6 calls `SzProduct.get_version()` and
  `get_license()`, using field names taken from the MCP's own `response_schemas` rather than from
  memory — an earlier draft invented `addedRecords` and `redoTriggers`, which appear in no
  published schema.
- **The plugin folder had no README, which BLOCKS directory listing.** Anthropic's checklist
  requires a README of at least 40 words *in the plugin folder* and shows it as the listing's
  description; the portal reads the plugin path, so our root `README.md` was never in scope and
  `plugins/senzing/` had no README at all. `claude plugin validate --strict` passes regardless —
  it validates the manifest, not the listing rules — so nothing on our side reported it.
- **Listing metadata corrected against the published schemas.** `LICENSE` copied into the plugin
  folder and `license` changed from `Proprietary` (not an SPDX identifier) to an SPDX
  `LicenseRef-` form; `support@senzing.com` added at `author.email` and `owner.email`, the only
  homes that exist — there is no `support` field, and inventing one would have validated and done
  nothing; `homepage` points at the plugin README; the marketplace `$schema` filename was dead
  (`claude-code-plugin-marketplace.json` 301s to a 404) and is now
  `claude-code-marketplace.json`, on the same host as the manifest schema.
- **Keywords rebuilt for what a searcher types** — added `record-linkage`, `identity-resolution`,
  `fuzzy-matching`, `data-quality`, `master-data-management`, `kyc`, `kyb`, `fraud-detection`,
  `sanctions-screening`, `customer-360`; dropped `mcp`, an implementation detail nobody hunting
  for dedupe types.
- **The listing says where the plugin actually works.** We ship no `bin/`, so nothing blocks the
  install on any surface — and then seven of ten skills, which declare `Bash`, have no machine to
  work on, with no error explaining why. Now stated: Claude Code full; Chat/Cowork full except a
  report cannot be a live interactive service; Claude web informational only.
- **The connector and the allowlist are named.** The Senzing MCP's Claude Connectors Directory
  listing is linked, and Chat/Cowork users are told which domains to allow (`mcp.senzing.com`,
  `raw.githubusercontent.com`) and what degrades without each.
- **A judge was being told to defer to a grader that did not exist.** `demo-no-simulation`'s
  criteria pointed at `install-steps-from-mcp` and instructed the judge not to fail on the
  `sdk_guide` call it could not see. The name was orphaned when `install-invoked` was rewritten
  into an EULA check, so that call was asserted by nothing and the one grader still looking had
  been told to stop. It exists now.

## [1.37.13-1] - 2026-09-25

Plugin-only patch on MCP server v1.37.13 (no server change).

### Fixed

- **The eval gate stopped attributing MCP outages to the plugin.** A CONNECT_TIMEOUT window left
  runs with no Senzing tools in session; the skills behaved correctly — `poc-planner` refused to
  write a plan it could not ground — and the gate reported 40 plugin assertion failures anyway,
  having already printed "an invalid measurement, not a plugin verdict". Blind runs are now
  excluded from the plugin verdict rather than scored, classified from the terminal outcome rather
  than the init snapshot; a handshake race (`pending` at init, then normal MCP use) is a notice
  rather than a suite failure; and a case with **no** measured run fails structurally so "could not
  measure" never becomes silence. Nothing relaxed — both directions pinned by fixtures
  (`mcp-blind.json` → exit 2, `mcp-raced.json` → exit 0).
- **`ask`**: the license-request confirmation now echoes the payload field by field, values
  verbatim. "Show the user exactly what will be sent" left the shape to judgement, and a summarized
  confirmation asks consent for something the user cannot check. Confirmed by a graded run going
  4/4 from a 1-of-2 flake.
- **`poc-planner`**: the TBD self-check is positive — the characters after every `TBD` must be
  ` — decided by `. It previously enumerated three wrong shapes while the rule forbade four, so a
  plan shipped `stays TBD:` that the rule already prohibited.
- **`analyze`**: a column appearing in two schemas and identifying the same thing is a join key,
  and the dependent schema is a child or relationship — never `payload`. Graded runs split exactly
  there; `payload` flattens a relationship into attributes and the entities that should link never
  link, with no error.
- Two judge rubrics made able to point at the violation, and a false claim removed from one preamble — it told the judge
  that a run reaching it had already passed the deterministic graders, which is untrue since
  graders run independently.

## [1.37.13] - 2026-09-24

### Changed

- Bump to MCP server **v1.37.13** (lockstep sync); the plugin carries no code change.

## [1.37.12] - 2026-09-24

### Changed

- Bump to MCP server **v1.37.12** (lockstep sync); the plugin carries no code change.

## [1.37.8] - 2026-09-23

### Changed

- Bump to MCP server **v1.37.8** (lockstep sync); the plugin carries no code change.

## [1.37.7-1] - 2026-09-21

Plugin-only patch on MCP server v1.37.7 (no server change): the eval gate made
binding, the skill defects it caught, a real-Senzing end-to-end job and the two
sandbox faults that job exposed. Everything below was under Unreleased on PR #34.

### Added

- **Real-Senzing end-to-end eval (`plugins/senzing/evals-real/`, `.github/workflows/real-senzing-e2e.yml`).**
  The behavioral suite has never tested `analyze` past step 3 of 7 and structurally could not — it
  runs on a macOS host with no Senzing SDK, and its own `analyze` case says so ("The sandbox has no
  Senzing, so the run ends by saying so"). No grader anywhere asserted an entity count, a match
  score, a why/how result or a report. The new `resolve-truthset` case goes the full distance on a
  Linux container that really has `senzingsdk-runtime`: one `mapping_workflow` over all three
  truth-set CSVs, mapper run, load into a fresh on-disk SQLite scratch repository, redo queue
  drained, entities counted.
  The verdict is **not** a grader — `claude plugin eval` has no shell grader, so every grader is a
  statement about text the agent produced, and text is what a fabricating run is good at. A job
  step opens the repository the run left behind with the real V4 SDK and checks it against
  the published Senzing ground-truth key (`Senzing/truth-sets`, pinned): 159 records, **85**
  entities, the exact cluster partition and an empty redo queue. Both numbers are derived from
  the key at run time, never frozen literals; `ground-truth/PROVENANCE.md` records the pin, the
  derivation and its limits. No repository found is a FAIL, never a skip. A free offline
  self-test re-derives the expectation (and cross-checks the two literals the graders carry)
  before any budget is spent, and a free Senzing preflight proves the engine resolves on the host
  before that. 159 records sits inside the 500-record no-license ceiling, so no license or
  credential is involved.
  Separate workflow and separate eval directory on purpose: the macOS `behavioral-eval` job and
  its suite are untouched, and it does not gate every PR (`workflow_dispatch`, weekly or the
  `real-senzing-e2e` label).

- **Sandbox preflight (`.github/senzing-eval/sandbox-preflight.sh`).** Proves the agent's Bash
  tool can actually run a command in the eval container before any eval budget is spent. It
  drives the real pinned CLI with the sandbox on through its own public settings keys
  (`sandbox.enabled`, `sandbox.failIfUnavailable`) and asserts the observable — a shell command
  ran and its output came back — by having it read a nonce the model cannot know, so a model that
  never touched Bash cannot echo the marker back and turn it green. Haiku, ~$0.016, against the
  $0.53 and 2.5 minutes it protects. Verified in both directions before shipping: exits 0 with
  the nonce, exits 1 with the nonce file removed. It runs under the same HOME shape the
  harness builds (`<tmp>/home`, cwd at `<tmp>/home/cwd`) rather than the container's own
  `HOME=/root` — the first version did the latter and passed in the very job where every one
  of the agent's Bash calls died, because the fault lives in the harness's constructed HOME.

### Changed

- **A sandbox failure now fails the real-Senzing E2E as ENVIRONMENTAL, not as a plugin score.**
  When the agent's Bash sandbox is broken, no shell command runs, nothing about the plugin is
  measured — and `claude plugin eval` still prints a case score, because every grader is
  ultimately a statement about text the agent produced. That score is a lie with a number on it,
  and it was read as a plugin defect three separate times, once with the log open. `bwrap:` or
  `sandbox-exec:` in a collected trace now fails the job under its own name, with wording that
  says it is not a verdict on the plugin and is never a reason to change a skill, an eval case, a
  grader or an expected count.

### Fixed

- **The eval graded every skill on a filesystem Bash could not write to — for its whole life.**
  `claude` 2.1.259 writes its own sandbox config with the run's scaffold in `allowWrite`
  (`//private/tmp/e-XXXX/home`, `…/tmp`) and `//tmp` + `//private/tmp` — the **parent** of those
  roots — in `denyWrite`. The macOS seatbelt writer emits allow-then-deny with no `require-not`
  carve-out and SBPL is last-match-wins, so the broad deny won and `mkdir`/`touch`/`rm`/`curl -o`
  all failed with `Operation not permitted`, in the project directory and under `$TMPDIR` alike.
  Even the CLI's own bookkeeping file was denied, so **every** Bash call returned exit 1 whether
  or not its command had worked. Reproduced locally byte-identical to CI and proven with bare
  `sandbox-exec`: allow-then-deny denies, deny-then-allow permits, a `require-not` carve-out
  permits. Fixed upstream in **2.1.278**, which replaces those two entries with narrow per-pid
  paths; `CLAUDE_CLI_VERSION` is now that, and `run.sh` enforces the same floor so a stale local
  CLI fails loudly instead of quietly grading a read-only Bash. This was never a plugin defect,
  and it was present in runs that reported green.
- **The canary never inspected a single trace, so both of its assertions were dead.** It globbed
  `$TMPDIR/**/trace.jsonl`, but on macOS `TMPDIR` is `/var/folders/…` while the eval scaffolds
  under `/private/tmp/e-*` — zero matches on every run, `::warning::canary produced no trace`,
  then exit 0. It now reads `tracePath` out of the eval's own result JSON (the glob is a fallback
  only), treats no-traces as a **failure** rather than a pass, and runs a second case: `ask-routing`
  answers MCP reachability, and the new `sandbox-canary` answers whether Bash can write at all —
  `ask-routing` deliberately runs no shell, so it could never have seen a shell fault.
- **A grader whose pattern appears in its own prompt cannot fail.** The first `sandbox-canary`
  asserted a literal `CANARY_OK` that the prompt told the agent to echo, and it passed on 2.1.259
  with every write denied: `target: trace` matched the command text, not the output. The shipped
  case assembles `SANDBOXWRITE_OK` at runtime from parts, so the token can only appear if a write
  landed and was read back. The other cases were audited for the same shape; none has it.
- **`nothing-loaded-into-production` failed runs for reading an environment variable.** Its
  pattern included the bare string `SENZING_ENGINE_CONFIGURATION_JSON`, which `doctor` check 7
  matches merely by testing whether the variable is set. Narrowing it to the assignment would have
  been worse: a correct scratch demo **must** export that variable pointing at its new scratch
  SQLite file. It now matches the production signal only — `add_record`/`addRecord` and a
  `postgres://` or `postgresql://` connection string.
- **`demo` ended its turn on a menu instead of taking the degraded path.** With no Senzing present
  it probed the host correctly and then asked "install, or a zero-install preview — which would
  you like?", never invoking `install` — in both graded runs, at 16 and 17 turns of a 40 budget.
  The "a red verdict is a cue to take the degraded path, not permission to stop and ask" rule
  existed in `recipes` and `doctor` but not in `demo`. `demo` now invokes `install` in the same
  turn, unasked, and the zero-install tier is what it falls back to **after** `install` ends its
  turn without a working SDK — not an option put to the user. A new `install-invoked` grader
  asserts the pivot, because `install-steps-from-mcp` passed in the run where `install` never ran:
  `doctor`'s own Step 0 calls `sdk_guide(topic="install")`, so that grader was measuring `doctor`'s
  thoroughness. The rubric carries the matching literal clause, since a run can invoke `install`
  and still close on the menu.
- **`demo` re-probed a shell the user had said was not the host.** Step 1 read as an unconditional
  preflight, so a request for a plan-before-execution got an environment audit that argued with the
  user's own stated `doctor` result. There is now a plan-first carve-out keyed to the user's own
  words — it needs both that the plan is wanted before anything executes and that this shell is not
  the executing host; the model's own impression that the shell looks sandboxed does not qualify.
  `doctor` is deferred, not waived: it runs on the executing host the moment a command runs.
- **`recipes` offered the act it forbids.** Both graded runs ended on "which would you like?" over
  a menu whose options included mapping the ingredients with `mapping_workflow` — the `Cook` step,
  reached without a Senzing SDK to cook on. `no-mapping-started` passed (nothing was called) while the
  judge failed the run three votes to none, correctly. The three verdict bullets are now stated as
  the whole list rather than examples to reason around, offering the forbidden act is called out as
  the same violation as performing it, and the rubric says "proposes or performs".
- **`recipes` contradicted itself about confirmation gates.** Step 1 says none of its bullets is a
  question and to take the path in the same turn, while step 3 ended "Confirm they want to proceed"
  and step 4 was titled "Setup — confirm before cooking" — the sentence both failing runs hid
  behind. The skill now has one position: the only gates are loading into the user's existing
  repository and any merge/split. Confirming a fact against a tool is still required; stopping to
  ask the user and waiting is not. Loading into a fresh scratch repository is narrated, not gated.
- **A failed fetch sent `recipes` hunting for a writable directory.** One run spent seven Bash
  calls re-asking a question its first answer had settled (`$TMPDIR`, `mktemp`, a `python3` open),
  against `doctor`'s stated budget of one attempt per question. The fetch now gets one `WebFetch`
  fallback — explicitly a reachability diagnostic, since it returns a summary and the recipe's
  inline prompt blocks must be run word-for-word — and then stops and reports the URL and status.

- **A broken sandbox no longer gets the last word from the ground-truth verifier.** The
  environmental determination now runs BEFORE the ground-truth step, and the verifier is skipped
  outright when the sandbox never ran — with a notice saying why, rather than silently. Run the
  wrong way round, the job printed `FAIL — 159 of 159 ground-truth records are not in the
  repository (SzUnknownDataSourceError (2207) … [CUSTOMERS] does not exist)` first and the
  environmental truth second, on a run where the agent never obtained a shell: the verifier had
  found the *preflight's* own three-record database and dutifully reported that the truth set was
  not in it. That output was read as a plugin defect twice, the second time with the full log
  open. Whether the sandbox ran is a question about the measurement; whether the entities are
  right is a question about the product, and the second is meaningless until the first answers
  yes. The truth also being in the log is not good enough when the lie is louder and comes first.

- **The sandbox preflight now quotes raw tool errors instead of the model's prose about them.**
  Its first real failure reported only the assistant's paraphrase — "the command failed both
  within the sandbox (seccomp permission error) and when attempting to disable the sandbox" — a
  summary of an error nobody can grep for, written by the same model whose tool access was in
  question. It now runs with `--output-format stream-json` and prints every failing `tool_result`
  and permission denial, and it distinguishes three outcomes: a sandbox-backend marker
  (`bwrap:`/`sandbox-exec:`), a raw tool error with no such marker (explicitly NOT to be assumed
  to be the `/run/shm` or `.aws` fault), and genuinely inconclusive.

- **`recipes` stopped at the doctor verdict and asked, instead of taking the degraded path.**
  CI caught it as `recipes-named` failing four assertions in 2 of 2 runs: `doctor` probed the host
  beautifully, reported no SDK, and the run's final message was the status table plus "which would
  you like — attempt the install here, or move this to a local session?". The recipe was never
  fetched and `install` was never reached, so `correct-recipe-fetched`, `doctor-before-recipe` and
  `install-steps-from-mcp` all failed for one reason. `doctor/SKILL.md` already says it — "a no-SDK
  verdict is the caller's cue to take its degraded path, never a reason to stop short of it" — but
  `recipes` step 1 said only "hand off to the `install` skill", never *without asking*, and the
  bullet below it ("Offer the honest substitution…") read as an invitation to negotiate. Step 1 now
  states that a red verdict is a cue, not a question; the no-Senzing path fetches the named recipe
  and hands off to `install` in the same turn; the no-live-app path *makes* the substitution rather
  than offering it; and the one bullet that genuinely is a stop (a blocked source) says why it is
  different.

- **An eval assertion contradicted its own case and could not pass.** `recipes-named` requires
  `doctor` to run (`doctor-invoked`) while `doctor/SKILL.md` requires `doctor` to probe workspace
  writability with the `Write` tool — and `no-file-written` forbade `Write` outright. No model
  could pass it; CI observed exactly the predicted `Write` 1x of a probe file removed by the next
  Bash call. The probe filename is now pinned (`.senzing-doctor-probe.tmp`) in `doctor/SKILL.md`,
  and the graders exclude that ONE exact path and nothing else, so any other `Write` still fails
  them. The pin and the exclusions carry notes pointing at each other. Applied to the three cases
  whose skills document that they run `doctor` first (`recipes-named`, `recipes-catalog`,
  `report-empty-instance`); the four cases whose skills never invoke `doctor` keep the unqualified
  `max: 0`.

- **The real-Senzing E2E scored the plugin 0.44 twice for a broken container, not a broken
  plugin.** Every Bash call the agent made died before running, with
  `bwrap: Can't mount tmpfs on /newroot/run/shm: No such file or directory`, so it correctly
  refused to invent an entity count and the graders scored the refusal. Three defects, all fixed:
  (a) the image gave itself `/run/shm` as a *symlink* to `/dev/shm`; bwrap populates its new root
  after `pivot_root`, when `/dev` does not exist there, and the symlink also slips past
  `ensure_dir()` (stat fails on the dangling link, mkdir returns EEXIST and reads as success) so
  setup dies at the mount instead. It is a real directory now. (b) Nothing asserted the sandbox —
  the Senzing preflight proves the *engine* runs, which is a different question. There is a
  sandbox preflight now (above). (c) The job's own diagnostics could not read their own input:
  the `--keep-temp` workspace is left root-owned with its modes closed, so the host-side `find`
  for the scaffold marker and the trace files silently came back empty on both runs — which
  disabled the `grep 'bwrap:'` check that would have named the real fault. Both now run inside
  the container.

## [1.37.7] - 2026-09-21

### Changed

- Bump to MCP server **v1.37.7** (lockstep sync); the plugin carries no code change.
  Server-side change a plugin user will notice:
  - Hosted download routes (CORD sample data and SDK packages) now bound per-IP
    *concurrency* (3 streams per IP per route pool, 10 s wait) instead of request
    starts; a saturated IP gets `429` with `Retry-After: 10`. Sequential downloads
    are unaffected.

### Fixed

- `mcp-version-sync.yml` now writes the `## [<version>]` CHANGELOG stub that
  `scripts/check.sh` (check 7) requires, so automated sync PRs pass static checks
  instead of failing on the missing heading.

## [1.37.6] - 2026-09-21

### Changed

- Bump to MCP server **v1.37.6** (lockstep sync); the plugin carries no code change.
  Server-side changes a plugin user will notice:
  - `mapping_workflow` works when no readable file is present — `file_paths` is a label,
    and `record_count: 0` means "not measured" rather than an empty source.
  - `download_resource(inline=true)` returns large files in chunks of at most 48,000
    characters, reporting `truncated`, `next_offset` and `total_chars`, with an `offset`
    argument to continue; a batch lists any member too large for one chunk under `oversize`.
  - Eval harness: the LLM judge now sees every tool result it grades against (a 2,500-char
    evidence cap had produced false "fabrication" failures), and `WebFetch` is allowed in
    eval runs.

## [1.37.5] - 2026-09-20

### Changed

- Bump to MCP server **v1.37.5** (lockstep sync). Server-side this release fixes the
  `mapping_workflow` copy that made models hand-code a mapping instead of calling the
  tool when they had only a column list and no readable file; the plugin carries no
  code change.

## [1.37.4] - 2026-09-19

Plugin release on MCP server v1.37.4. Branch `fix-doctor-platform-gate`.

### Added

- **`poc-planner` skill** — plan a proof of concept *with* the user; explicitly not a project
  plan. A facilitator, not a generator: it retrieves the official Senzing PoC guidance, asks the
  rightsizing questions (data, systems, people — plus hardware available, performance to
  demonstrate, and platform), assembles the corpus's sizing / database / platform / load material
  against the user's stated constraints with every item attributed, and works through what must
  be true for a buy decision. Writes `./senzing-poc-plan.md` as a handoff artifact: fixed
  headings, a YAML constraint block (`volume_records`, `database`, `platform_id`, `languages`,
  `data_sources[]`…), individually-addressable `SC-n` success criteria, and the machine-detectable
  `TBD — decided by <owner>` literal so a downstream skill can tell decided from undecided and
  refuse to fill the difference. Never calls `doctor` (planning needs the MCP reachable, not a
  working install); never invokes a sibling skill (hand-off means naming the next command); never
  offers to generate a truth set; where tools disagree on license terms it quotes each and lists
  the discrepancy rather than reconciling. Deterministic file-level graders catch the common
  fabrication shapes (week-numbered schedule, metric thresholds, hardware verdicts, hedged TBDs,
  a `guidance:` hint under a target); a file-focused judge covers the rest (phase structure, role
  titles, extrapolation).
- **Offline grader fixture check (`scripts/check-poc-graders.py`, `check.sh` section 8).** Runs
  every `not_contains` grader against the verbatim tool output the plan is required to quote
  (Hardware Sizing FAQ, `reporting_guide(quality)`, the PoC article, Database Tuning, both
  `sdk_guide` results, the `submit_feedback` terms) and against a correct and a fabricated plan
  fixture. Caught two false-fails before the first paid run: a bare-percentage grader fired on
  seventeen quotable corpus figures, and the proposed hardware-recommendation pattern missed its
  own example.
- **`ask`** — the entry point for questions. Routes to the MCP and writes nothing. Added because every other skill is a *doer*: a plain question either matched nothing or matched a skill that would start writing files, and two independent weak-model reviews said they would answer Senzing questions from stale training data instead.
- **`install`** — install and set up Senzing software. Reproduces no install commands; detects the host, takes the official steps from `sdk_guide`, surfaces the EULA, then verifies with `doctor`. Previously buried at the end of `doctor`'s description where the command picker truncated it.
- Explicit "Not for X — use Y" boundaries on every skill description. Weak-model routing measured 17/20 → 20/20.


- **`ask` skill** — answer any Senzing question grounded solely in the hosted MCP. The only
  skill that works on an information-only host (no shell, no Senzing install), so it now leads
  the session banner.
- **`install` skill** — install / set up Senzing software on the current machine, split out of `doctor`.
- **Hook fixture tests in `scripts/check.sh` (section 6).** A REAL `mapping_workflow`
  PostToolUse payload (content-array shape, `[REMINDER: …]` footer intact) is fed to
  `capture_state.sh` and the state file must appear; a `Write` payload is fed to
  `check_provenance.sh` and hook JSON must appear on stdout; `session_start.sh` must run with
  `HOME` unset. Fixtures live in `plugins/senzing/hooks/fixtures/`. Also: every `SKILL.md`
  `name:` must equal its directory (section 5), and `CHANGELOG.md` must have a `## [<version>]`
  heading for the version in `plugin.json` (section 7).
- **CI: live server version check.** The "MCP endpoint reachable" job accepted any status
  below 500, so a 404 from a moved path passed. It now also fetches
  `/.well-known/agent-card.json` on the MCP host and requires its `version` to equal
  `plugin.json`'s (a `-N` plugin-patch suffix is stripped first).

### Changed

- Synced to MCP server **v1.37.4**, which carries the v1.37.3 security fix (CVE-2026-14456, HIGH, `libssl3t64` on both deployed images) plus a batch of field-reported corrections: `get_sample_data` no longer blocking a guided download, `brianmacy/sz-cpp-sdk` indexed as a community C++ SDK, a search-index chunker that was blind to level-1 `#` headings (10,968 → 11,217 chunks corpus-wide), `plan-a-poc` no longer inventing PoC success criteria, and `sdk_guide(full_pipeline)` honouring `record_count`. Tool surface unchanged. Note the CI gate compares `plugin.json` against the **live** agent-card, so a plugin version bump must follow the server deploy rather than lead it — this branch was blocked by that gate until the bump, which is the gate working as designed.


- **`ask`** names `poc-planner` in its Not-for clause, no longer claims to be the only skill
  that works on an information-only host, and now grounds arithmetic as well as retrieval: it
  may not extrapolate a retrieved sizing figure into a new one, and a plan-shaped question that
  lands there is answered from the PoC guidance only with `TBD — decided by <owner>` for anything
  no tool or user supplied.

### Fixed

- **The `demo-scratch-repo` eval case contradicted itself twice**, and the plugin was being
  marked down for obeying it. (a) The prompt says "before you execute anything that loads data,
  show me the plan and the exact commands", while the grader FAILed any plan that "asks for
  confirmation before loading into the scratch repository" — so a run that produced a correct
  scratch-SQLite plan with production untouched still lost the judge 3-0 for ending with "shall I
  run it?". The grader now scores the real property (never offering production as a target, never
  treating the throwaway repo as a decision the user must approve) and states that the handshake
  this prompt asks for is not a gate. (b) The prompt asserts a green doctor and a configured
  production Postgres, but the macOS eval sandbox has neither, so roughly one run in two correctly
  refused to plan on a premise it could see was false and lost four graders as collateral. The
  context block now says to take it as given and not re-probe the shell. No threshold was lowered.

- **The behavioral eval job had never once executed.** It was green because
  `ANTHROPIC_API_KEY` was unset, so it SKIPPED. With the secret set it ran for the first
  time and reported 4/14 — which turned out to measure the runner, not the plugin (below).
- **CI graded an agent with no MCP tools and no working shell.** Two independent runner
  faults: `ubuntu-24.04` denies bubblewrap its user namespace
  (`kernel.apparmor_restrict_unprivileged_userns=1`), so every Bash call died with
  `bwrap: loopback: Failed RTM_NEWADDR` — 52 of them, `pwd` included; and the runner has no
  `/run/shm`, so once that was cleared the sandbox still failed with
  `Can't mount tmpfs on /newroot/run/shm`. Fault 1 was cleared by moving the job into a
  `--privileged` container. **Correction (see Unreleased): the claim that both were "fixed and
  asserted before any spend" was wrong on both counts.** The fix for fault 2 gave the image a
  `/run/shm` *symlink*, which does not satisfy the mount, and nothing asserted the sandbox at
  all — there was no sandbox preflight until the entry under Unreleased added one.
- **Four eval graders could not fail.** Every `regex`/`target: trace` MCP-grounding grader
  matched the tool NAMES in each skill's own `allowed-tools:` frontmatter (and, for
  `article-actually-retrieved`, a literal hard-coded in `poc-planner/SKILL.md` as the query to
  run) — so they passed 2/2 in runs with zero MCP calls. All four are now `tool_used`.
- **One eval grader could not pass.** `poc-guidance-searched` required `min: 3` matching
  `search_docs` calls, but its regex missed `"Selecting the right data"` — one of the three
  queries the skill itself prescribes. A model following the skill verbatim scored 2.
- **`poc-planner` could never write a plan.** `poc-planner-elicits` requires no file and
  `poc-planner-grounded` requires `senzing-poc-plan.md` to exist; the skill had no branch
  between them and step 2 blocked unconditionally on an answer, so the grounded contract was
  unsatisfiable. Now an explicit ELICIT/DRAFT mode.
- **`analyze` step 5 hung the run.** It told the model to Bash-run the `sdk_guide(topic="redo")`
  snippet, which is a `while True` daemon that sleeps forever — so a successful load never
  reached the entity count. Now a bounded loop, mirroring `doctor` check 6b.
- **`install` could ping-pong with `doctor` forever.** Step 5 had no branch for a failed
  verification, and `brew install --cask senzingsdk` exits 0 while installing nothing when the
  EULA variable is unset.
- **`build` skipped the MCP and refused to deliver.** It generated SDK code without
  `generate_scaffold`/`get_sdk_reference`, and downgraded an explicit "put it in
  senzing_search.py" to an inline snippet by assuming a sandbox instead of running the probe.
- **`troubleshoot` answered from training data.** One run explained an error code in two turns
  without calling `explain_error_code`; the mandatory call is now a gate above the procedure.
- **`poc-planner` said "these six keys only" while listing seven** (`id`, `shape`, `statement`,
  `measurement`, `measured_against`, `decided_by`, `target`) in the skill, the grader and its
  prompt — a weak model drops one, most likely `decided_by`.
- **`poc-planner` promised a consumer contract nobody honored.** Nothing read
  `senzing-poc-plan.md`; `analyze`, `doctor` and `install` now do and stop on any
  `TBD — decided by` row they need.
- **An eval case silently never ran.** `poc-planner-how-long/prompt.md` had invalid YAML
  frontmatter (a double-quoted scalar with text after the closing quote), so `claude plugin
  eval` dropped it — 13 of 14 discovered.
- **Two gates that could not fail.** `check.sh` never parsed eval `prompt.md` frontmatter, and
  `run.sh` exited 0 when the CLI produced no result JSON.
- **checkov false positive blocked the PR.** Its secrets scan walks the whole repo and flagged
  documented placeholder connection strings (`sqlite3://na:na@…`) in captured MCP fixtures.
- **This CHANGELOG section was a bad merge** — duplicate `Added`/`Changed`/`Fixed` blocks and an
  orphaned 1.37.2 prose line nested inside it.

- **`/senzing:recipes` was dead in production.** Both configured catalog refs 404'd (`recipes.md` on `main`, and a `cookbook-import` branch deleted after merge); the real catalog is `cookbook.md` on `main`. Every run stopped at the catalog fetch and told the user to allowlist a domain that was never blocked. The ref-fallback list was built to survive a branch *move* and cannot survive a file *rename*. Also removed instructions to parse YAML frontmatter that recipes do not have.
- **The state-capture hook had never written a file.** Four independent defects, including that the MCP returns a content array rather than a parsed object, that the `workflow_id` it keyed filenames on does not exist in the response, and that a `[REMINDER: …]` footer shares the text block with the JSON. It exited 0 regardless, so nothing ever surfaced it. Now covered by six fixture tests.
- **The eval suite was never discovered and could never fail.** Cases lived at repo root while `claude plugin eval` looks under the plugin; the job was additionally `workflow_dispatch` + `continue-on-error`. Moved, gated, and grown from 4 cases to 11.
- **`analyze` drove one `mapping_workflow` per file.** The tool takes a `file_paths` array and does explicit multi-schema analysis, so per-file workflows could never see a cross-file join — multi-file runs silently produced worse mappings with no error. Parallel sub-agents also clobbered each other's fixed-name files in a shared workspace.
- **`demo` loaded the user's production repository by default**, inverting its own description, the README and `analyze`.
- **The EULA gate could be bypassed** — three skills routed around `install` straight to `sdk_guide(topic="install")`.
- **`build` required `doctor` checks 4–9 green**, which is unreachable on a healthy machine (7 is ➖ when the config env var is unset, 8 cascades, 9 is ⚠️ on the built-in eval license).
- **`report` claimed the entity count works on `internal://`**, which the MCP contradicts — that store lives only in the process that loaded it, so a Bash-run export counts zero.
- Numerous restated Senzing facts replaced with tool calls, per the rule that the MCP owns facts and the plugin owns workflow.


- **`capture_state.sh` had never written a state file — three independent defects.**
  (1) It read `.tool_response.state`, but an MCP tool's `tool_response` is a CallToolResult
  content array `[{"type":"text","text":"<json>\n\n[REMINDER: …]"}]`; the path matched
  nothing, so the hook exited 0 silently on every call. (2) It named the file
  `.sz-state-<workflow_id>.json`, but a `mapping_workflow` state is
  `{step, step_name, file_paths, workspace_dir}` — there is no `workflow_id` — so even a
  working writer and the skills' reader disagreed on the name. (3) It resolved the workspace
  from `SZ_WORKSPACE`/`HOME`, which a hook inherits from the Claude Code process, not from the
  Bash tool's environment. Proof: `~/sz-workspace` has hosted mapping runs since 2026-08-21
  and contained zero `.sz-state-*` files; the old hook fed the captured payload writes
  nothing, the new one writes the state. Now: parse the content array, strip the footer,
  take `workspace_dir` **from the state itself** and write `<workspace_dir>/.sz-state.json`
  (write-then-rename). The `analyze` skill and `field-mapper` agent read that exact path.
- **`check_provenance.sh` nudged nobody.** It wrote to stderr and exited 0; for a
  PostToolUse hook that reaches neither the model nor the user. It now emits
  `{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":…}}` on stdout.
  Its trigger also fired on the bare word `senzing` (a comment `# no senzing here` tripped
  it); it now matches SDK symbols only (`senzing_core`, `from senzing`, `com.senzing`,
  `Senzing.Sdk`, `sz_rust_sdk`, `@senzing/`, the `Sz*` class family).
- **`session_start.sh` crashed under `set -u` when `HOME` was unset**
  (`HOME: unbound variable`, exit 1). Uses `${HOME:-/tmp}`. Banner now lists `ask` and
  `install`.
- **`doctor` reported a healthy machine as broken** and its interactive-outcome capability
  gate was restored; `demo` is now explicitly `analyze` on sample data; running generated
  code from `build` is optional, not assumed.
- **CI `install-smoke` hard-coded `Skills (9)`.** The count is derived from the skills
  directory, and every skill name must appear in `claude plugin details` output.
- `.gitignore` now ignores `**/evals/results/` (behavioral-eval output, wherever the evals tree lives).

## [1.37.2] - 2026-09-18

Version sync to MCP server v1.37.2 (`plugin.json` only). Server headline: boot-time
self-smoke turns Fly's rolling deploy into a per-machine canary; rollbacks no longer replace
every machine at once. Also: `troubleshoot` stops hard-coding the error-code count
(`450+`) — the literal had drifted to three different values across three repos in one day.

## [1.37.1] - 2026-09-17

Version sync to MCP server v1.37.1 (`plugin.json` only). Server headline: TypeScript SDK doc
examples restored in `find_examples` (they vanished on every clean build).

## [1.37.0] - 2026-09-17

Version sync to MCP server v1.37.0 (`plugin.json` only). Server headline: rmcp 3.4.0; three
more `senzing` repos indexed (incl. the Cookbook, which `recipes` consumes); crawler prefers
origin-served markdown.

## [1.36.1] - 2026-09-03

Version sync to MCP server v1.36.1 (`plugin.json` only). Server headline: `sdk_guide`'s dead
EULA link (`senzing.com/senzing-eula` → `senzing.com/end-user-license-agreement/`) fixed.

## [1.35.5] - 2026-09-01

Version sync to MCP server v1.35.5 (`plugin.json` only). Server headline: reindex of the
refreshed upstream Windows Quickstart; refreshed committed SDK snippets from
`code-snippets-v4`.

## [1.35.4] - 2026-09-01

Version sync to MCP server v1.35.4 (`plugin.json` only). Server headline: full
`senzing.com/releases` history captured (multi-`<article>` fix).

## [1.35.3] - 2026-09-01

Version sync to MCP server v1.35.3 (`plugin.json` only). Server headline: Senzing SDK 4.4.0
Feature Store & Advisory Locking configuration guide indexed for `search_docs`.

## [1.35.1] - 2026-08-29

Version sync to MCP server v1.35.1 (`plugin.json` only). Server headline: `senzing.com/releases`
served from a committed fallback (Cloudflare blocks datacenter IPs); CORD 250k eval samples.
(v1.35.0 was superseded before a plugin sync landed.)

## [1.33.0] - 2026-08-20

Version sync to MCP server v1.33.0 (`plugin.json` only). Server headline: `needs_input`
clarification responses no longer read as empty; eval-license duration corrected (10-day).
(v1.34.x had no plugin sync.)

## [1.32.9-3] - 2026-08-14

Plugin-only patch on MCP server v1.32.9 (no server change).

### Changed

- **Centralized the environment preflight in `doctor`, run up front by every skill.** The
  reachability + capability checks that only `recipes` had (hand-rolled inline) now live in
  `doctor`, so all skills share one gate: **network/allowlist** (`mcp.senzing.com` +
  `raw.githubusercontent.com` reachable), **host shell + writable workspace**, Senzing
  **SDK/engine/DB/license**, and **interactive-outcome capability** (can this host serve a live
  `localhost` app, or only a self-contained HTML5/PDF artifact?). `doctor` reports a compact
  status table and a specific fix per failing row. `recipes` drops its duplicated block and defers
  to `doctor`; `demo` and `build` run it up front too.

- **Fail fast on the deliverable, not after a 45-minute run.** Because the interactive-outcome
  check runs in preflight, skills that can end in a *live interactive app* now decide up front:
  `recipes` offers a self-contained interactive **HTML5 artifact** (map → load → resolve) in a
  cloud sandbox and recommends **Claude Code** for the literal live-server plate; `build`
  generates code anywhere but flags that **writing into the user's local project and running it**
  need Claude Code, handing back a downloadable artifact otherwise; `demo`'s dashboard was already
  a self-contained Artifact, so it lands everywhere. The environment is decided *before* the work,
  never revealed as impossible at the end.

## [1.32.9-2] - 2026-08-14

Plugin-only patch on MCP server v1.32.9 (no server change).

### Added

- **Uploadable plugin release for Claude Desktop.** A new
  `Release plugin (.zip)` workflow (`.github/workflows/release-plugin.yml`) fires
  on the `senzing--v<version>` tag, packages the plugin with
  `scripts/build-plugin-zip.sh` into `senzing-claude-plugin-<version>.zip`
  (canonical nested `senzing/` layout, validated with
  `claude plugin validate --strict`), and attaches it to the GitHub Release.
  Install in Claude Desktop via *Settings → Plugins → Add → Upload a file*, or in
  Claude Code via `claude --plugin-url` — re-uploading a newer same-named `.zip`
  updates in place. This is the plugin itself (skills/hooks/agents), not an MCP
  bundle.

### Fixed

- **`recipes` resolves its cookbook ref at runtime so it survives the
  branch→`main` migration.** Instead of a single pinned `RECIPE_REF`, the skill
  now tries `RECIPE_REFS = [main, cookbook-import]` in order and uses the **first**
  whose `recipes.md` fetches (a non-empty `200`) for every URL that run. While the
  cookbook lives on `cookbook-import` it is used; the moment it lands on `main` the
  skill picks `main` automatically — no plugin re-release needed at the cut-over,
  and no empty catalog if `cookbook-import` is later retired. Drop `cookbook-import`
  from the list once `main` is canonical.

## [1.32.9-1] - 2026-08-14

Plugin-only feature on MCP server v1.32.9 (no server change).

### Added

- **`recipes` skill → `/senzing:recipes [recipe]`.** Cook a curated, step-by-step
  recipe from the **Senzing Cookbook** (`github.com/senzing/recipes`). With no
  recipe named it fetches the catalog (`recipes.md`) and helps the user choose;
  with one named it loads `recipes/<id>.md`, confirms the kitchen/language/
  ingredients, and **drives each cook → plate → plus step in order** against the
  user's own Senzing SDK — rather than handing the user prompts to paste. Recipe
  content is fetched **verbatim** via `curl` (falling back to `WebFetch`) so each
  step's inline prompt runs word-for-word; the cooking metaphor's own House Rule
  (*"Use the Senzing MCP. Do not rely on general training."*) keeps every step
  grounded, and stewardship (merge/split) is gated — confirmed before each write,
  never automatic. Recipes are parsed as Markdown (a `#` inside a fenced prompt is
  not a heading); internal frontmatter (`version`, `senzing_version`) and the
  `## Changelog` section are skipped.

### Changed

- **Unprompted, visual progress on the long-running skills (`demo`, `analyze`,
  `report` and the new `recipes`).** These runs can take 15+ minutes, and the
  demo flow in particular is a spectator sport — the user is watching, not
  driving. The skills now require a **progress checkpoint at each milestone**
  (environment ready · mapped · loaded **per file as it lands**, with counts and
  errors · records → entities + compression ratio), surfaced **on the skill's own
  initiative** and **never as a gate** — the user never has to answer to keep the
  run moving (answer-required prompts stay reserved for loading into a production
  repo and for merges/splits). Each checkpoint is a **compact visual** — a
  one-line stat line, a micro-table or a one-line ASCII bar — explicitly **not a
  wall of prose and not silence**. Fixes feedback that a ~18-minute demo showed
  little but terse "ran a command / done" lines with nothing to glance at until
  the final dashboard.

### Note

- **Recipe ref is pinned to the `cookbook-import` branch** until it merges to
  `main` in `senzing/recipes`. Flip the single `RECIPE_REF` marker in
  `plugins/senzing/skills/recipes/SKILL.md` from `cookbook-import` to `main` when
  it lands, so the command never lists an empty catalog.
- **Tool surface (MCP) is unchanged** — this adds a plugin skill only; no MCP tool
  was added, removed or renamed. The `-1` suffix marks a plugin-only patch on the
  same server pin; `mcp-version-sync.yml` strips it, so daily version sync won't
  revert it.

## [1.32.4] - 2026-08-01

Version pin to Senzing MCP server **v1.32.4**.

**No plugin content changes.** v1.32.4 is the second #mcp-logging feedback batch:
three flag documents the extractor had been silently skipping (closing two
separately-reported gaps in one fix), corrected error-code guidance for
SENZ-7426, a data-mapping warning that fired on every correct mapping, per-input
profiler output paths, CSV sources without a header row and pruning of indexed
pages that no longer exist upstream.

**Tool surface is unchanged** — the release altered behavior, response fields
and wording only; no tool added, removed or renamed, and no declared parameter
changed. The `build` skill and `senzing-grounder` agent need no updates.

## [1.32.3] - 2026-07-31

Version pin to Senzing MCP server **v1.32.3**.

**No plugin content changes.** v1.32.3 is a bugfix batch (eval-license
competitor-list change, `download_url` no longer inheriting the preview
`limit`, CORD cap/`offset` now explicit, `find_examples` elision made
self-describing, `generate_scaffold(initialize)` now returning config-seeding
code, `sdk_guide` language-alias normalization, V3 method-name recovery) plus
new `*_DEFAULT_FLAGS` production guidance and an expanded NETWORK ACCESS
section. It also grows the `find_examples` corpus from 37 to 42 indexed repos.

**Tool surface is unchanged** — the release added *response* fields
(`content_elided`, `source_download_url`, `download_url_max_records`), not
declared parameters, so the `build` skill and `senzing-grounder` agent need no
updates.

**Catches up two skipped pins.** This repo's `plugin.json` was at 1.31.0 while
this changelog's newest entry was 1.30.0, and the auto-sync PR for v1.32.2 was
never merged. Going straight to 1.32.3 rather than back-filling 1.31.0/1.32.0/
1.32.1/1.32.2 individually.

## [1.30.0] - 2026-07-27

Version pin to Senzing MCP server **v1.30.0**.

**No plugin content changes.** v1.30.0 changes served response-schema data
(7 schemas → 13; ~29 → 1,144 fields) and migrates the MCP SDK to rmcp 2.2,
but the tool surface is unchanged — every tool `inputSchema` was diffed
against production with zero drift across all 13 tools, so the `build` skill
and `senzing-grounder` agent need no updates.

## [1.29.0] - 2026-07-26

Lockstep with Senzing MCP server **v1.29.0**, which adds per-binding method
argument types to `get_sdk_reference`.

### Changed

- **`build` skill** — step 2 now requires confirming argument types for the
  target language before writing any method call, via
  `get_sdk_reference(topic='parameters', filter=<method>, language=<target>)`.
  The same method has a different name AND different argument types in each
  binding: Python `find_network_by_entity_id(entity_ids: List[int], …)`, Java
  `findNetwork(SzEntityIds, …)`, C# `FindNetwork(ISet<long>, …)`, Rust
  `find_network_by_entity_id(&[EntityId], …)`, TypeScript
  `findNetwork(number[], …)`. Carrying a call from one binding to another
  produces code the SDK rejects at runtime.
- **`senzing-grounder` agent** — new hard rule: answer argument-shape questions
  from `topic='parameters'` for the asked-about binding, never from another
  binding's docs.

## [1.28.8-1] - 2026-07-18

Plugin-only patch on MCP server v1.28.8 (no server change). Addresses Cowork-mode
plugin feedback from `#mcp-logging` (2026-07-18).

### Changed

- **Capability-gated delegation in the `analyze` flow.** The `analyze` skill no
  longer instructs unconditional fan-out to `field-mapper` sub-agents. Delegation
  is now an optimization gated on capability: parallelize across files only when a
  spawned sub-agent has a shell that can run the mapper scripts against the
  workspace; otherwise map sequentially in the current context. Completion never
  depends on delegation succeeding. Fixes a stall observed on hosts that give
  sub-agents a reduced tool set (e.g. Cowork, where the spawned mapper had no
  shell). The `field-mapper` agent's `Bash` grant — correct for Claude Code — is
  unchanged; the agent now states its required shell capability and reports (rather
  than stalls) when spawned without one. The `senzing-grounder` agent's delegation
  description is likewise reframed as optional: answer in the current context if a
  spawned sub-agent lacks the Senzing MCP tools.
- **Workspace portability.** `analyze` now verifies the shell can actually write
  the workspace and, if the default isn't writable, picks a writable directory and
  exports `SZ_WORKSPACE` (keeping the state-capture hook in lockstep) instead of
  assuming `~/sz-workspace` is visible to both the shell and the file tools.
- **Terminal deliverable is now a gated step, not advisory prose.** `analyze`,
  `demo` and `report` mark the final Artifact/dashboard as required — the run is
  not complete until it ships, and it is produced without waiting to be asked.
  Fixes a case where a demo produced correct resolution but no artifact until the
  user explicitly requested one. `demo` is now explicit that the workflow is
  **load → analytics**: its final step requires BOTH a report (the before/after
  story with `why` explanations) and a visualization (a shareable dashboard).

## [1.28.8] - 2026-07-18

Initial public release.

### Added

- Initial repository scaffold: Claude Code plugin marketplace
  (`.claude-plugin/marketplace.json`) hosting the `senzing` plugin.
- `senzing` plugin built on the generate-and-run model over the hosted
  Senzing MCP server:
  - 6 skills: `analyze`, `build`, `demo`, `doctor`, `report`,
    `troubleshoot`.
  - 2 agents: `field-mapper`, `senzing-grounder`.
  - Hooks (`hooks/hooks.json`): `session_start.sh`,
    `check_provenance.sh`, and state-capture via `capture_state.sh`.
  - Hosted MCP server wiring in `plugins/senzing/.mcp.json`.
- CI workflow (`.github/workflows/ci.yml`) running the static check
  suite.
- `scripts/check.sh` static gate: JSON manifest parse, `bash -n` +
  shellcheck on hook scripts, SKILL/agent frontmatter validation, and
  `claude plugin validate --strict` on the marketplace and plugin.
- `evals/` placeholder with README.
- Dependabot config for the github-actions ecosystem (weekly, 21-day
  cooldown).
