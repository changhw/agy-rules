# Code Review & Diff Verification Guardrails

- **No Quoting or Diff Attribution from Memory or Summaries**: Never quote source lines, cite exact line numbers/identifiers, or classify `git diff` / `git diff --cached` hunks from memory or from a compacted `<CONTEXT_SUMMARY>`.
- **Mandatory Re-Verification Before Reporting Findings**:
  1. Before reporting any code defect or quoting a code block, verify that the exact lines are visible in raw `read_file`, `git show`, or `git diff` output within the active (uncompacted) context window. If they are not present (e.g., after context compaction), re-read the exact line range first.
  2. Before claiming a line or block was added, modified, or omitted by a patch or staged index, verify its presence in the actual `git diff` / `git diff --cached` output rather than inferring diff boundaries from full-file reads.
  3. Never cite an external paper or specification equation's sign/factor without reading the verbatim source; if unavailable, state that it was not directly verified instead of inferring it from code.
  4. Verify defining predicates before using strict mathematical qualifiers (*orthogonal*, *solenoidal*, *iff*), check partial flag combinations and cross-field counterexamples before making universal claims, and cross-check report prose equations (especially weak↔strong sign flips) against tested code.
  5. In macro/flag verification harnesses, never assume omitting `-DFOO` disables a macro `#define`d in an `#include`d header—verify distinct branches (`-cpp -E` or `out(ON) != out(OFF)`) and disclose every harness simplification (stripped guards, mocked transforms, unit vs. end-to-end scope).
