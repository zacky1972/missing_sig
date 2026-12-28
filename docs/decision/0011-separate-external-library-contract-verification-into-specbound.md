# Separate External Library Contract Verification into SpecBound

Date: 2026-12-28.

Status: Accepted project separation. Framework design, integration, and proofs
remain pending.

## Context

[Decision 0005](0005-reuse-typer-and-build-certified-missing-function-inference.md)
selects TypEr reuse and certified MissingSig processing for the capabilities
TypEr does not provide. Describing the reused component's contract is part of
making that certification boundary explicit.

The trial recorded in
[decision 0007](0007-do-not-use-lynx-to-specify-typer-core.md) stopped at an I/O
dependency, and Lynx's documented scope made that route unsuitable for obtaining
the intended `typer_core` specification. Decisions
[0008](0008-formalize-public-documentation-conservatively.md) and
[0009](0009-treat-declared-typespecs-as-documentation.md) instead select public
documentation, including declared typespecs, as the specification basis.

[Decision 0010](0010-missingsig-must-not-require-unspecified-or-undefined-typer-behavior.md)
requires MissingSig itself to uphold the specification that it must not require
unspecified or undefined behavior from TypEr. Recording an external contract
does not establish that MissingSig satisfies this obligation.

The developer identifies a broader research problem: describe external OSS API
contracts in Lean from public specifications, and verify that Elixir clients
respect those contracts even when the library cannot be handled directly by
Lynx. This problem extends beyond undefined-function type inference. The
[initial prior-work review](../research/specbound-prior-work-and-research-position.md)
also identifies substantial existing work on API usage and modular verification.

## Decision

Separate the reusable framework for this problem into a research project named
**SpecBound**, with the proposed Hex package name `spec_bound`. The name refers
to keeping library usage within the bounds of its documented specification.
The Hex API check on 2026-12-28 found no package under `spec_bound` or `specbound`;
this is a point-in-time observation, not a reservation or publication.

SpecBound's intended scope is to formalize external library contracts in Lean
from public API documentation and declared typespecs, and support verification
that the Elixir programs using those libraries satisfy their usage obligations.
This includes libraries outside the direct scope of Lynx. The connection
between actual Elixir code, the formal model, and the external library's stated
contract must be explicit, together with assumptions and unsupported cases.

Use MissingSig's interaction with TypEr as the initial application case.
MissingSig retains its type-inference purpose, its certified-processing direction,
and the obligation in decision 0010. Separating the framework does not discharge
that obligation: MissingSig must supply and justify its application-specific
connection to the contract and the evidence for the properties it claims.

SpecBound owns the research into reusable contract descriptions and client
verification. MissingSig owns its inference semantics, TypEr integration, and
the application of the resulting framework to its own processing. Exact
interfaces, artifact exchange, and division of implementation work require
later specification and usage validation.

Retain the documentation policy of decisions 0008 and 0009. Preserve gaps rather
than inventing guarantees, and retain the exact obligation of decision 0010
rather than substituting a weaker result-interpretation policy. A checked client
proof under an external contract does not itself prove the external library's
implementation conforms to that contract.

## Options and Consequences

| Option | Benefit | Limitation and disposition |
| --- | --- | --- |
| Keep the whole framework inside MissingSig | Keeps one project and a direct route to the TypEr use case. | Couples reusable external-library verification to one inference tool and broadens its purpose. Not selected. |
| Separate SpecBound and retain MissingSig as the first application | Gives the general verification problem its own scope while retaining a concrete motivating case. | Adds interface, version, and documentation coordination. Selected. |
| Stop at an informal TypEr contract | Requires less initial formalization work. | Does not provide the intended machine-checked evidence for MissingSig's usage obligation. Not selected as the solution. |

Record related work and critical comparisons in the research note. Reuse of
existing ideas and tools must be evaluated before claiming a new verification
method. No effort saving, novelty, or completed certification is established
by creating a separate project.

This decision records project scope and responsibility. It does not create a
repository or package, install a dependency, select framework APIs, or provide
a Lean definition or proof. AGENTS.md, runtime source, tests, and earlier records
are preserved.
