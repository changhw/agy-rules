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
  5. **External Literature & Specification Equations**: Never cite an equation's sign, factor, or tensor convention from a paper, manual, or specification without reading the verbatim source text in context. If the primary text is unavailable or unreadable (e.g., unfetched URL or unsearchable scan), state explicitly that it was not directly verified—never infer a paper's printed sign from code behavior or secondary notes.
- **Mathematical Qualifiers & Universal-Claim Gate**:
  - Never attach strict mathematical qualifiers (*orthogonal*, *solenoidal*, *conservative*, *self-adjoint*, *necessary and sufficient / iff*) without explicitly checking their defining algebraic predicate (e.g., `a · b == 0`, `div(F) == 0`).
  - Separate *code/linearization modularity* from *multi-equation physical/domain closure consistency* across feature-flag matrices. Evaluate every cell—especially partial `OFF/ON` combinations—and test every distinct vector/term structure (e.g., parallel `|| B` vs. cross-field `B × grad(f)` on boundaries) for counterexamples before stating universal conditions or conclusions.
- **Report-Equation & Sign-Convention Consistency Gate**:
  - Lock a single explicit sign-convention ledger across all sections of a technical report and flag any conflict between sections immediately.
  - Cross-check every equation written in report prose—especially weak-to-strong PDE back-translations (e.g., integration by parts flips the sign of divergence terms: `∫ v div(F) dV = -∫ F · grad(v) dV + ∫ v F · n dS`)—term-by-term against verified reference equations or test scripts so prose never diverges from tested code.
- **Verification Harness Branch-Distinction & Scope Disclosure Gate**:
  - Omitting `-DFOO` on the compiler CLI does **not** disable a macro unconditionally `#define`d inside an `#include`d header. Whenever verifying macro or flag combinations, confirm distinct preprocessed branches (`cpp` / `gfortran -cpp -E -P`) or assert `out(ON) != out(OFF)` on a non-degenerate test input. Never adjust the reference oracle to match an accidentally active macro while keeping an `OFF` / `noFoo` label.
  - Explicitly disclose every harness simplification in the report (e.g., stripped outer guards, mocked DFT replacing FFTW, unit subroutine calls vs. full CLI/binary pipelines) so kernel-level checks are never overstated as end-to-end coverage.
