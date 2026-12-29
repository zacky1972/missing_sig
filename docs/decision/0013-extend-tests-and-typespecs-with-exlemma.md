# Extend Tests and Typespecs into Formal Specifications with ExLemma

Date: 2026-12-29.

Status: Accepted direction for the next specification activity. Candidate
formalization, developer validation, and implementation remain pending.

## Context

[Decision 0012](0012-use-unchanged-specbound-and-formalize-missingsig-additions.md)
keeps SpecBound unchanged and focuses the next work on specifying the additional
MissingSig code needed to use it. Before that formalization, the developer wants
to apply the ExLemma approach: start with the tests and typespecs already defined
in MissingSig and SpecBound and extend them into formal specifications.

The [RubyLemma research](../research/rubylemma-techniques-for-inference-and-validation.md)
discusses candidate specifications and distinguishing cases. ExLemma remains
the working name for the proposed Elixir-oriented workflow, not an installed tool.

## Decision

Reflect this approach in AGENTS.md and use it for the next specification work:

1. Identify the existing tests, assertions, fixtures, and typespecs in both
   projects that constrain their interaction. Preserve expected results,
   assumptions, and the distinction between API examples and stub behavior.
2. Propose formal specifications, including Lean descriptions, for the MissingSig
   additions: request preparation, treatment of SpecBound reports, and the
   MissingSig-specific processing needed to produce its expected reports.
3. Make generalization beyond the examples explicit. Compare alternative
   candidates through boundary and distinguishing cases, and obtain developer
   validation before implementing the reviewed specification.
4. Where supported, check the candidates against the original cases and declared
   domains. Retain source/model correspondence, assumptions, and unchecked
   obligations; a checked example is not a complete inference or usage proof.

The immediate review material includes the five Discovery and Selection tests,
the TypEr control case requiring an empty candidate map, SpecBound's eight API
cases, and both modules' typespecs. These inputs constrain different reports:
SpecBound's incomplete checking report is not an inferred empty candidate map.
Keep the analyzed user's source distinct from MissingSig's own TypEr-using code.

## Options and Consequences

| Option | Assessment |
| --- | --- |
| Formalize the new code without first connecting the existing cases | Can overlook the current input/output expectations and the integration boundary. Not selected for the next activity. |
| Generalize the tests automatically and accept the first fitting candidate | Several candidates can explain the same examples; stub outputs and broad typespecs do not determine intended behavior. Not selected. |
| Use the cases and typespecs to propose, compare, and review formal candidates | Selected. Concentrates the work on the MissingSig additions and makes unsupported assumptions visible before implementation. |

No actual ExLemma implementation is assumed. Record manual and AI-assisted work,
actual tool runs, and checked evidence distinctly. Investigate conflicts through
AGENTS.md rather than weakening tests or inventing external API guarantees.

Decision 0012 continues to keep SpecBound in its current stub form. The TypEr
usage obligation in decision 0010 remains in force; passing the existing tests
does not discharge it. This decision changes the guidelines and next method of
specification work, not the implementation, tests, dependencies, or prior records.
