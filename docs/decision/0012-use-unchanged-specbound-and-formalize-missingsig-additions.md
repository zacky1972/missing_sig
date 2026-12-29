# Use Unchanged SpecBound and Formalize the MissingSig Additions

Date: 2026-12-29.

Status: Accepted direction. Specification formalization, usage validation, and
implementation remain pending.

## Context

[Decision 0011](0011-separate-external-library-contract-verification-into-specbound.md)
establishes SpecBound as the reusable framework and MissingSig's TypEr usage as
its initial application. The [API-fit assessment](../research/specbound-api-fit-for-typer-usage-verification.md)
finds that the current SpecBound API and stub can support an initial integration
exercise, although they do not establish completed verification.

MissingSig's existing tests require the Discovery and Selection report and an
empty candidate map for the TypEr control case. They do not currently assert a
SpecBound interaction. Its present `infer/2` stub always returns the first report.

The developer directs that SpecBound remain unchanged and that the MissingSig
implementation corresponding to these existing test cases be replaced with one
using SpecBound. The developer wants to focus on the additional MissingSig code
and consider formalizing its specification next.

## Decision

1. Keep SpecBound in its current development-stub form for this stage. Do not
   require new SpecBound behavior or completed verification to begin this work.
2. Plan to replace MissingSig's implementation for the existing test cases with
   an implementation that uses SpecBound. Preserve the existing expected reports
   and the distinction between the two inputs; installing a dependency alone
   would not implement this direction.
3. Focus the investigation on code that must be added or changed in MissingSig.
   Make explicit which responsibilities SpecBound supplies and which remain in
   MissingSig, including preparation of the checking request, treatment of its
   report, and processing needed to produce MissingSig's expected results.
4. Next, consider formalizing the specification of that additional MissingSig
   code: its inputs, outputs, assumptions, required properties, and connection
   to the existing cases. Develop usage examples and expected outcomes for
   developer validation before implementing the replacement.

The subject of SpecBound checking and its connection to MissingSig's actual
TypEr usage must be explicit. The source analyzed by `MissingSig.infer/2` and
MissingSig's own TypEr-using code are different subjects. Do not assume that the
current checking report supplies inferred types or establishes function availability.

Preserve `:development_stub` and `:not_performed` evidence semantics. An incomplete
SpecBound report must not become a verified result, and an empty candidate map
must not be inferred merely from incomplete verification. The full obligation
in [decision 0010](0010-missingsig-must-not-require-unspecified-or-undefined-typer-behavior.md)
remains in effect; passing the present tests does not discharge it.

## Options and Consequences

| Option | Assessment |
| --- | --- |
| Extend SpecBound into a verifier before working on MissingSig integration | Would expand the immediate scope and obscure what code the client still needs. Deferred. |
| Continue MissingSig's reports without using SpecBound | Could address test expectations but would not exercise the directed integration. Not selected. |
| Keep SpecBound unchanged, specify MissingSig's additions, then implement the reviewed interaction | Selected. Concentrates attention on the client's missing responsibilities while keeping the current evidence boundary visible. |

Existing tests alone cannot demonstrate the new integration requirement. Its
usage examples must make the actual interaction and treatment of its result
reviewable. The added-code specification is the next subject of work; no module
layout, inference algorithm, proof mechanism, dependency configuration, runtime
placement, or new acceptance-result schema is selected by this decision.

This record does not implement the replacement, alter SpecBound, change the
existing tests, or claim successful inference or proof. AGENTS.md and earlier
records are preserved.
