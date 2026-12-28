# Treat Declared Typespecs as Documentation

Date: 2026-12-28.

Status: Accepted clarification of decision 0008.

## Context

[Decision 0008](0008-formalize-public-documentation-conservatively.md) selected
documentation as the basis of the external TypEr contract, with conservative
treatment of API-specific and unspecified matters. Its initial wording
incorrectly excluded retrieved typespec declarations from that basis.

The developer clarified that typespecs belong to documentation and may
supplement the specification. The
[contract research](../research/documentation-based-typer-contract.md) is
updated to reflect that scope.

## Decision

Include **declared typespecs and their referenced type definitions** within
the documentation used to formalize TypEr's contract. They may supply declared
API input/output structure that prose documentation leaves unstated.

A declaration may be retrieved from matching source or BEAM metadata, as in
the [typespec retrieval research](../research/typer-api-typespec-retrieval.md).
Record its origin, target version, and relevant type dependencies. Retrieving
a typespec from a source file does not make analysis of the function body part
of this documentation-based specification policy.

Interpret declarations within their scope. For example, `run(opts()) :: :ok`
describes the normal-return type; it does not establish totality, absence of
errors, or semantic correctness of every printed specification. A callback's
declared type likewise does not establish its effects or termination.

Retain decision 0008's conservative treatment where prose and typespecs leave
behavior unspecified. Do not fill those gaps with favorable assumptions or
implementation observations. Distinguish declared typespec documentation from
inferred signatures, execution results, and proofs of conformance.

This clarification supersedes decision 0008's typespec-exclusion statements.
It does not adopt implementation-body analysis as the normative basis, change
the rejection of the Lynx route, or establish a Lean specification or proof.

## Options and Consequences

| Option | Assessment |
| --- | --- |
| Exclude typespecs from documentation | Discards useful declared interface information and contradicts the developer's intended scope. Rejected. |
| Include declared typespecs as documentation and retain conservative interpretation | Selected. Supports API structure and type dependencies while keeping behavioral gaps visible. |
| Treat typespecs as a complete behavioral specification or proof | Overstates what the declarations establish. Rejected. |

The documentation-based policy remains in effect with this corrected scope.
AGENTS.md, runtime implementation, tests, and dependency settings are unchanged.
