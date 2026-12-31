---
name: scientific-code-audit
description: >-
  Rigorous mathematical, physical, FEM/FV/FD weak-form, Jacobian linearization,
  and test-harness workflow for auditing scientific and numerical computing code
  (MHD, fluid/plasma physics, PDE solvers, Fortran/C++/Python). Use when reviewing
  physics or numerical model changes, deriving weak forms or Fréchet derivatives,
  comparing code against research papers, or building complex-step/FD verification suites.
---

# Scientific Code Audit Workflow

Follow these five stages in order whenever auditing numerical PDE solvers, physics models, weak-form discretizations, analytical Jacobians, or diagnostic modules.

## Stage 1: Sign, Coordinate & Normalization Ledger

1. Write an explicit, single-source-of-truth ledger before analyzing equations:
   - Coordinate handedness, volume element, metric/scale factors (e.g., `1/R` in cylindrical gradients/divergences/curls), and basis-vector derivatives (`∂_φ e_R = e_φ`, `∂_φ e_φ = -e_R`).
   - Primary variable definitions (e.g., `A_3 = R A_φ`, reference velocity frame `U = V_i - V_dia`).
   - PDE stress/pressure-tensor sign convention (`+div(τ)` vs. `-div(τ)` on the RHS).
   - Time-discretization and assembly sign between RHS (`Qvec`) and Jacobian (`Qjac`) for **both** volume terms (e.g., `amat = P - Δt θ Qjac`) and boundary terms (e.g., `ELM += Δt θ Qjac`).
2. Compare against cited papers **only** from verbatim text in the active context:
   - When a PDF or URL is unreadable (e.g., scan without text layer or unretrieved article), explicitly mark the paper equation as unverified.
   - Reconcile sign discrepancies via physical principles (e.g., positive damping/relaxation power) and document whether the difference originates in the paper's convention rather than guessing the paper's printed sign from code.

## Stage 2: Strong ↔ Weak Form, Decomposition & Boundary Audit

1. Verify every integration by parts explicitly with its boundary integral:
   `∫_Ω v ∇·F dV = -∫_Ω F · ∇v dV + ∫_{∂Ω} v (F · n) dS`.
   - When translating weak-form code back into strong-form PDEs for a report, derive the sign independently from the identity above rather than copying the weak-form sign.
2. Check **all** flux structures on open/natural boundaries separately:
   - `B · n = 0` only annihilates field-aligned fluxes (`F_∥ · n`).
   - For cross-field/diamagnetic fluxes (`F_⊥ ∝ B × ∇f`), evaluate `(B × ∇f) · n = (n × B) · ∇f`, which can remain nonzero even when `B · n = 0`.
3. Before naming or simplifying a field decomposition `J = J_1 + J_2`:
   - Test orthogonality explicitly (`J_1 · J_2 == 0`? Do not call non-orthogonal splits "orthogonal").
   - Test divergence individually (`∇·J_1` and `∇·J_2` can each be nonzero even when `∇·J == 0`). Never apply `∇·J == 0` to individual pieces.
4. For spatially varying profile coefficients (e.g., `τ(ψ_N)`, `μ(ψ_N)`):
   - Check whether placing the coefficient inside vs. outside `∇·(...)` matches the stated velocity/flux definition in the RHS.
   - Note separately whether the Jacobian freezes profile derivatives (e.g., `δτ = 0`).

## Stage 3: Feature-Flag Matrix Audit (Code Modularity vs. Physical Closure)

For every combination of compile-time macros and runtime switches (especially `OFF/ON` and `ON/OFF`), fill a two-column assessment:

| Flag Combo | Code / Linearization Modularity | Multi-Equation Physical Closure |
|---|---|---|
| `ALL OFF` | Compiles; RHS/Jacobian consistent? | Baseline model |
| `A ON, B OFF` | Compiles; RHS/Jacobian consistent? | Self-consistent reduced closure? |
| `A OFF, B ON` | Compiles; RHS/Jacobian consistent? | Does it mix incompatible species/velocities across coupled equations (e.g., pressure vs. Ohm's law)? |
| `ALL ON` | Compiles; RHS/Jacobian consistent? | Full intended model |

Never collapse code-level independence into an unqualified claim of physical consistency across all combinations.

## Stage 4: Production-Code Verification Harness & Branch-Distinction Protocol

1. Compile verbatim production Fortran/C++ routines or extracted kernel blocks against an **independent** first-principles Python weak-form oracle (do not translate the production Jacobian as the reference).
   - Use complex-step differentiation (`h ≈ 1e-25`) for analytic branches, orthogonal dual numbers + complex-step for nested derivatives (e.g., `div(curl(...))`), and exact constraints (`∇·B = 0`, `J = ∇×B`, `∇·J = 0`).
   - Quantify both pre-fix (`HEAD`) and post-fix errors where applicable.
2. **Guard against silent preprocessor override**:
   - Check whether source files `#include` a header containing unconditional `#define`s. Simply omitting `-DFOO` on the compiler CLI will **not** toggle such a macro off.
   - Rewrite a temporary copy of the header (or override via preprocessor flags) and verify distinct preprocessed output (`gfortran -cpp -E -P`) **and** assert `max|out(ON) - out(OFF)| > tol` on a non-degenerate state.
   - Never silently adjust a Python reference oracle to match an accidentally active macro while keeping an `OFF` / `noFoo` label.

## Stage 5: Pre-Delivery Prose, Recommendation & Limitations Audit

Before finalizing the audit report:
1. Cross-check **every** displayed equation in the report prose term-by-term (signs, factors of `1/2`, `γ`, `γ-1`, `R`, `1/R`) against both the source code and the verified test oracle.
2. Check every internal cross-reference across sections to ensure no contradiction in sign convention or terminology (e.g., stress tensor sign in literature section vs. derivation section).
3. **Verify every prose vanishing / symmetry explanation (`X ≡ 0`)**: Substitute explicit field/fixture definitions into the Stage 1 component equations—or inspect the actual numerical array produced on the test fixture—before asserting that a component vanishes by symmetry/alignment (e.g., `B_pol ⊥ ∇ψ` makes `|B_pol × ∇p|` proportional to `|∇ψ · ∇p|`, not `|∇ψ × ∇p|`) or explaining why a regression test missed an injected fault.
4. **Audit every proposed fix or optimization snippet**: Trace the full declaration → initialization → write → downstream-read lifecycle of every buffer touched by any suggested patch (or compile-test it with `-fcheck=all -Wuninitialized`). Never suggest narrowing a loop over variables without verifying all downstream reads of its output arrays remain initialized.
5. **Verify proposed test non-degeneracy & calibrate severity by reachability**: Confirm `max|out(clean) - out(faulty)| > tol` on every suggested regression-test fixture (branch entry alone is insufficient if symmetry makes the target value `0` at the probed point). Reserve `P0–P2` for defects reachable through supported call chains and in-scope inputs; grade internal-helper pre-conditions, optional cleanups, and out-of-scope topology notes as `P3`, and do not generalize scope-specific guards (such as boundary codes) across unverified topologies.
6. Add an explicit **Verification Scope & Limitations** table distinguishing:
   - What was executed verbatim (unit subroutines, isolated `.o` targets, direct-quadrature kernels).
   - What was simplified or stubbed (stripped outer `#ifdef` or row guards, mocked DFT replacing FFTW, synthetic headers).
   - What was **not** executed (full end-to-end diagnostic CLIs such as `jorek2vtk`/`new_diag`, full executable linking, physical simulation cases).
