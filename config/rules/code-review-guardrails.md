---
trigger: always_on
---

# Code Review & Diff Verification Guardrails

- **No Quoting or Diff Attribution from Memory or Summaries**: Never quote source lines, cite exact line numbers/identifiers, or classify `git diff` / `git diff --cached` hunks from memory or from a compacted `<CONTEXT_SUMMARY>`.
- **Post-Compaction Tool-Call Gate**: Whenever a turn begins after context compaction (i.e., `<CONTEXT_SUMMARY>` is present), treat all findings, identifiers, equations, sign conventions, and test counts inside `<CONTEXT_SUMMARY>` as unverified notes—even if the summary states that verification is complete. Never emit a code review or technical report in a post-compaction turn without first calling `read_file` (or `run_command` / `git diff`) to load the exact target lines into the active context window.
- **Mandatory Re-Verification Before Reporting Findings**:
  1. Before reporting any code defect or quoting a code block, verify that the exact lines are visible in raw `read_file`, `git show`, or `git diff` output within the active (uncompacted) context window. If they are not present (e.g., after context compaction), re-read the exact line range first.
  2. Before claiming a line or block was added, modified, or omitted by a patch or staged index, verify its presence in the actual `git diff` / `git diff --cached` output rather than inferring diff boundaries from full-file reads.
  3. Before claiming a variable or derivative is unguarded, stale, or active across a preprocessor branch (`#ifdef` / `#ifndef` / `#else`), trace **every** occurrence of that identifier between its declaration, initialization, intermediate reassignments/resets, and point of use in the file (or preprocess the file with `cpp` / `gfortran -cpp -E -P` to inspect the actual active branch).
  4. Apply the same active-window verification requirement to all auxiliary technical claims in a review, including identifier names, sign and normalization conventions, array dimensions/block names, and test file/function names and counts. Never invent replacement helper names without verifying whether an existing variable or reset already handles the case.
