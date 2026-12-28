# Develop Recursive TypEr Prototypes on dev

Date: 2026-12-28.

Status: Accepted development workflow. Prototype results and new usage cases
will be recorded as they are observed.

## Context

[Decision 0005](0005-reuse-typer-and-build-certified-missing-function-inference.md)
selected TypEr reuse and certified MissingSig processing for the missing
capabilities. The developer clarified the next working method: start with
the current code and a minimal executable Elixir prototype, then use
MissingSig recursively when the prototype work calls for it.

## Decision

1. Develop the smallest Elixir prototype that takes the current code unchanged
   and obtains the results available from TypEr. Keep the input source,
   invocation, output, and limitations traceable. Generated analysis input is
   an adaptation for TypEr, not a replacement implementation of the input's
   undefined functions.
2. When this work leads to a concrete need to use MissingSig itself, record
   that interaction as a new MissingSig usage example and implement its
   expected behavior as a test. The developer expects such tests may remain
   RED while the required inference is absent. Preserve that evidence rather
   than extending the fixed stub merely to make the tests pass.
3. Apply the same TypEr-prototype workflow to the new test-case code. Refactor
   the prototype as needed so the original input and new cases share the
   analysis path. Record what TypEr actually reports, separately from the
   results required of MissingSig.
4. Use the `dev` branch for these records and implementations. The developer
   has created that branch locally. Keep experimental and incomplete work
   identifiable; do not merge or push it as part of this task.

Defer changes to AGENTS.md. This decision records the working method for this
development without revising the general guidelines.

## Rationale and Consequences

| Choice | Assessment |
| --- | --- |
| Fully settle the processing architecture before the first executable prototype | Makes design questions explicit, but delays direct evidence about using TypEr with the current code. Not the selected next step. |
| Start with a minimal prototype and recursively record MissingSig needs as executable cases | Selected. Makes integration behavior and missing capabilities visible through concrete inputs. Requires careful separation of observed TypEr output, expected MissingSig behavior, and remaining proof work. |
| Supply special-case stub results or skip new tests to keep the suite GREEN | Conceals the development gap. Not selected; expected RED results remain visible on `dev`. |

Recursive use means applying MissingSig to code arising in its own development;
it does not establish that MissingSig already performs inference. A failure
against the fixed report is evidence of an unmet case, not certification.
Do not invent missing helper APIs solely to create a recursive example.

The exact recursion cases and shared-code changes follow the actual prototype
work. Investigate unexpected failures under AGENTS.md; the expected failure of
a newly specified inference case is not authorization to choose an inference
implementation. Record assumptions, supported inputs, and the scope of results.
