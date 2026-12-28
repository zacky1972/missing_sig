# Formalize Public Documentation Conservatively

Date: 2026-12-28.

Status: Accepted direction. The Lean contract and its validation remain pending.

Clarified by [decision 0009](0009-treat-declared-typespecs-as-documentation.md):
declared typespecs are documentation and may supplement the contract. The
typespec exclusion recorded below is superseded by that clarification; the
conservative treatment of unspecified behavior remains in effect.

## Context

[Decision 0007](0007-do-not-use-lynx-to-specify-typer-core.md) rejects Lynx as the
means of obtaining `typer_core`'s formal specification. The
[documentation-based contract research](../research/documentation-based-typer-contract.md)
compares three alternatives: public documentation only; documentation with
retrieved typespecs; and those sources supplemented by implementation checks.

The developer selects the first option and directs conservative treatment of
API-specific and unspecified matters.

## Decision

Use **public documentation only** as the normative basis for the formal
contract of the external TypEr component. Record the source, version, section,
and interpretation of each formalized statement. Preserve the context and
qualifications of the published behavior.

MissingSig must not require unspecified behavior or undefined behavior from
TypEr, and must strictly uphold this specification. This requirement is
recorded in [decision 0010](0010-missingsig-must-not-require-unspecified-or-undefined-typer-behavior.md).
It is an obligation on MissingSig's specification and implementation;
conservative modeling of TypEr does not replace it.

Treat API-specific behavior and gaps in the documentation conservatively.
Do not fill them with favorable assumptions about successful execution,
return values, errors, output structure, or analysis guarantees. Leave
unsupported guarantees unspecified and expose unresolved correspondence,
particularly between CLI documentation and `{ :typer_core, :run, 1 }`.

A conservative model must preserve uncertainty rather than silently exclude
undocumented outcomes. Limit the scope or strength of a guarantee when its
premises cannot be justified. Do not present an unsupported case as verified,
and do not force proofs through impossible preconditions. The concrete Lean
representation and any runtime response policy will be designed separately.

Earlier typespec retrieval and source observations remain recorded evidence,
but do not become additional contract guarantees under this choice. A modeling
convention or an explicitly stated external assumption must not be attributed
to the documentation. Any later proposal to strengthen the evidence basis
requires explicit reconsideration of this decision.

Lean checking of the resulting specification or conditional MissingSig proofs
will not establish that the actual TypEr implementation satisfies the contract.
Keep that external trust boundary visible. Validate the documented contract
through concrete usage examples before implementing the corresponding model.

## Options and Consequences

| Option | Assessment |
| --- | --- |
| Public documentation only, with conservative treatment of gaps | Selected. Keeps the normative basis clear and avoids undocumented guarantees; may leave weaker or conditional results. |
| Public documentation plus retrieved typespecs | Adds interface structure, but expands the evidence basis and still leaves behavioral gaps. Not selected. |
| Documentation, typespecs, and targeted implementation checks | Helps explain the current API, but increases dependence on implementation details and their maintenance. Not selected. |

This decision selects a specification policy, not a completed Lean definition
or proof. It preserves the TypEr reuse and certified MissingSig direction of
[decision 0005](0005-reuse-typer-and-build-certified-missing-function-inference.md)
and the rejection of the Lynx route in decision 0007. AGENTS.md, existing
implementation, tests, and earlier records are unchanged.
