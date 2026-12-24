# Code Review & Diff Verification Guardrails

- **No Quoting or Diff Attribution from Memory or Summaries**: Never quote source lines, cite exact line numbers/identifiers, or classify `git diff` / `git diff --cached` hunks from memory or from a compacted `<CONTEXT_SUMMARY>`.
- **Mandatory Re-Verification Before Reporting Findings**:
  1. Before reporting any code defect or quoting a code block, verify that the exact lines are visible in raw `read_file`, `git show`, or `git diff` output within the active (uncompacted) context window. If they are not present (e.g., after context compaction), re-read the exact line range first.
  2. Before claiming a line or block was added, modified, or omitted by a patch or staged index, verify its presence in the actual `git diff` / `git diff --cached` output rather than inferring diff boundaries from full-file reads.
