# MissingSig Must Not Require Unspecified or Undefined TypEr Behavior

Date: 2026-12-28.

Status: Accepted requirement. Formalization, enforcement, and evidence of
implementation conformance remain pending.

## Context

[Decisions 0008](0008-formalize-public-documentation-conservatively.md) and
[0009](0009-treat-declared-typespecs-as-documentation.md) establish the
documentation-based contract policy, including declared typespecs and
conservative treatment of gaps.

The developer additionally requires that MissingSig itself must not require
unspecified behavior or undefined behavior from TypEr, and must strictly
uphold that specification. The assistant's misinterpretations are preserved
in [issue 0001](../issues/0001-misread-missingsig-obligation-as-non-reliance.md).

## Decision

**MissingSig must not require unspecified behavior or undefined behavior
from TypEr. MissingSig must strictly uphold this specification.**

This is a normative requirement on MissingSig. Its specification must express
the requirement, and its implementation must conform to it. Maintain this
obligation throughout the design and refinement of MissingSig's processing
and its interaction with TypEr.

Merely avoiding claims about particular TypEr results does not satisfy this
requirement. Conservative modeling of the external component also does not
replace MissingSig's obligation to comply with its own specification.

The formal expression of the requirement, the means of enforcing it, and the
evidence of conformance must be developed and reviewed separately. This
decision does not select input restriction, output handling, or another
particular mechanism as the complete solution. Recording the requirement is
not evidence that it has already been implemented or proved.

## Options and Consequences

| Interpretation | Assessment |
| --- | --- |
| State only that MissingSig does not rely on a particular undocumented result | Does not express the full obligation requested for MissingSig. Not an adequate replacement. |
| Treat a proposed input-restriction mechanism as the decision itself | Prematurely selects how to enforce the requirement instead of recording the requirement. Not selected here. |
| Require MissingSig to uphold the specification that it must not require unspecified or undefined behavior from TypEr | Selected. Keeps the obligation on MissingSig explicit and makes conformance a subject of subsequent specification and verification. |

Decision 0008 is clarified accordingly. The documentation/typespec policy of
decision 0009 remains in effect. AGENTS.md, the runtime implementation, tests,
and dependency settings are unchanged by this documentation correction.
