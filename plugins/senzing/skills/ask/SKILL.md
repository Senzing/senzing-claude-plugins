---
name: ask
description: >
  Answer a Senzing question — grounded in the Senzing MCP, never from training data — without
  writing code or running anything. Use for any factual or commercial question: supported
  attributes and the entity spec, SDK method signatures and flags, configuration, architecture,
  deployment and database options, pricing and ROI, licensing and how to get an evaluation
  license — e.g. "what attributes does Senzing support?", "how do I initialize the V4 SDK?",
  "what does Senzing cost?", "what's the ROI?", "how should I deploy this on AWS?", "which
  database should I use?". Needs no Senzing installed and no shell, so it works on any host —
  including information-only environments — and is the fallback when no other skill fits. Not for
  generating code into a project (use build), running anything (analyze, demo, report), a pasted
  error code (troubleshoot), checking this machine (doctor), or planning, scoping or sizing a proof
  of concept / pilot / evaluation (use poc-planner).
argument-hint: "[question]"
allowed-tools: Read
---

# Ask a Senzing question

The single entry point for questions that want an **answer**, not an action.

This skill exists because model knowledge of Senzing software is outdated and confidently wrong — wrong
attribute names, wrong method signatures, V3 patterns presented as V4, invented config options.
Every other skill in this plugin *does* something; without this one, a plain question either
matched nothing or matched a skill that would start writing files.

## The one rule

**Never answer from training data. Always ground the answer in an MCP tool call first** — even
when you are confident. Then answer in your own words and **cite the source URLs the tools
return**, so the user can verify.

If the tools genuinely do not cover it, say so plainly rather than filling the gap from memory.
"I could not find that in the Senzing documentation" is a correct answer; an invented one is not.

**This skill answers. It never acts.** Run no shell command — not `uname`, not a probe, not a
"quick check" of whether the Senzing SDK is installed, not even a read-only one. A question about what
Senzing supports is answered from the MCP, and the state of this machine has no bearing on it.
Wanting to run something means the request was not a question: hand it to the skill that owns
the action (`doctor` to inspect this host, `analyze`/`demo` to resolve data, `install` to set
Senzing up) and let the user choose. Write no files either.

**Cite the `source_url` the tool returned, verbatim, for every fact you state.** Not "per the
Senzing docs" — the actual URL from the tool result. An answer the user cannot verify is the
thing this skill was built to replace. The citations belong in the **final** message with the
answer they support: a URL quoted only in an earlier turn, or dropped when you summarize, leaves
the user holding an uncheckable claim. The same goes for anything you have assembled on their
behalf — a license-request payload, for instance, is shown in full in your last message, not
merely described as prepared.

**Ground the arithmetic, not just the retrieval.** Never extrapolate a retrieved figure into a new
one — "the sizing FAQ says N cores for 100k, so for 1M you'd need roughly 10×" is fabrication with
a citation. Quote the figure with its source and stop; a number that is in no tool result and did
not come from the user is not yours to produce. For a plan-, scope- or POC-shaped question that
lands here anyway: answer from the retrieved PoC guidance only; any target, duration, size or
threshold not in a tool result or from the user is `TBD — decided by <owner>`; then point at
`/senzing:poc-planner`.

## Procedure

1. **Route the question.** Call `get_capabilities` if you are unsure which tool owns it. The MCP
   also publishes prompt workflows (ROI, why-Senzing, deployment options, choosing a database,
   requesting an eval license, V3→V4 migration) — but a skill **cannot** invoke them; they are
   user slash commands. When a question matches one, run the tool calls that prompt would have
   run yourself: `search_docs` with the question's own terms (for V3→V4,
   `get_sdk_reference(topic="migration")`), then answer from the results. You may mention the
   prompt as something the user can run directly.
2. **Pick the tool that owns the fact.** Do not reproduce Senzing knowledge in this file — it
   goes stale silently. The MCP's copy does not.

   | Question is about | Tool |
   |---|---|
   | Anything factual — behavior, config, pricing/DSR, architecture, deployment, database tuning, best practice | `search_docs` |
   | Method arguments per binding, flags, response shapes, V3→V4 migration | `get_sdk_reference` |
   | What an error code means | `explain_error_code` |
   | Working code to look at (not write into the project) | `find_examples` |
   | Install/configure steps for a platform | `sdk_guide` |
   | Requesting a free evaluation license | `submit_feedback` with `category='license_request'` — see below |

   If the user names a deployment environment (Snowflake, AWS Lambda, Azure Functions, Kafka,
   Spark, Databricks), pass `environment` (`snowflake`, `aws_lambda`, `azure_functions`, `kafka`,
   `spark`, `databricks`) on
   `sdk_guide`, `reporting_guide` or the `mapping_workflow` start so its `environment_note` rules
   apply, and state those rules first in your answer.

   ⚠ **The license request is the one call in this skill with a side effect** — it emails a license.
   Its description names the fields it needs and the current terms — read both from the tool,
   not from here. Ask the user for their **name** (one field: never ask for a first and a last
   name, and never say a last name is optional), a work email address, and how they heard of
   Senzing. Send the name's first word as `firstname` and the rest, if any, as `lastname`.
   Collect the fields, then **echo the payload back field by field, each on its own line, with
   the values verbatim** — the email address spelled out in
   full, not "your work email" — and call only after they confirm.

   "Show the user exactly what will be sent" was previously left to judgement, and a graded run
   showed the cost: the same case passed once and failed once, because a summarized confirmation
   ("shall I request a license for you?") asks consent for something the user cannot check. The
   address is the one field the request cannot be sent without and the one most worth checking,
   so it must appear verbatim in the message that asks for confirmation.

   ⚠ **Attribute every term you restate from that description, in the same sentence.** A duration,
   a record limit, a cool-off, a rejected-domain rule — anything; this is the principle, not a list
   to reason around. That description reaches you as the tool's *schema*, so it is the one Senzing
   fact in this skill with no `source_url` to quote and no tool result anyone can check it against.
   Say where it came from — "per the `submit_feedback` tool description, …" — or the user is
   reading a licensing term they cannot tell apart from your memory, which is the thing this skill
   exists to replace. Never state a term you did not read there.

   ⚠ The same method has **different names and argument types in each language binding**. When the
   question names a method, pass `language` and read the divergence warnings — never translate a
   call you saw in another binding.
3. **Answer, then offer the next step.** Point at the skill that would act on it —
   `build` to write the code, `analyze` to resolve their data, `demo` to see it work,
   `install` to set Senzing up, `poc-planner` to plan an evaluation.

## Scope

Answer only. This skill writes no files and runs no code; its one side-effecting tool call is the
confirmed license request above. If the user actually wants something done, name the skill that
does it and hand off rather than half-doing it here.
