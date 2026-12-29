# MissingSig Development Guidelines

## Purpose

Develop MissingSig as an open source Elixir project for inferring candidate
input and output types of undefined functions from their use in caller code.
Keep the development process public and traceable, from the initial concept
through specifications, documentation, implementation, and verification.

## Development Process

1. **Clarify the concept and refine the specification.** The developer organizes
   the concept in natural language. The developer or generative AI then
   progressively describes operations, inputs, outputs, constraints, and required
   properties as formal specifications.

   **Extend tests and typespecs through the ExLemma approach.** Use existing
   inputs, assertions, fixtures, and declared domains to propose formal
   specifications, including Lean descriptions. Preserve expected results
   separately from observed runs and stub behavior. Make generalizations,
   assumptions, and unspecified cases explicit; finite examples and typespecs
   do not determine a complete contract. Compare competing candidates through
   boundary and distinguishing examples, and obtain developer validation before
   implementing the reviewed specification. When formal checks are supported,
   check the candidate's relationship to the original cases and record the
   assumptions, source/model connection, and unchecked obligations. Investigate
   conflicts using the problem-handling step; do not change existing expectations
   merely to fit a candidate.

   Under [decision 0012](docs/decision/0012-use-unchanged-specbound-and-formalize-missingsig-additions.md),
   start with MissingSig's and SpecBound's existing tests and typespecs to specify
   the additional MissingSig code while SpecBound remains unchanged. ExLemma
   names the proposed workflow, not an installed or completed tool; record actual
   tool use separately. [Decision 0013](docs/decision/0013-extend-tests-and-typespecs-with-exlemma.md)
   records this direction.

2. **Critically evaluate design options.** Whenever design choices arise,
   assess each option against the intended usage. Use consistent criteria and
   concrete examples to compare usability, assumptions, caller effort, failure
   behavior, runtime and maintenance costs, benefits, and drawbacks. Make
   trade-offs and unresolved questions explicit before selecting an option,
   and record the reasons for adoption or rejection. Keep choices open when
   requirements or evidence are insufficient. Revisit the assessment when
   requirements change.

3. **Validate the specification through documentation.** The developer or
   generative AI generates usage examples, expected results, and explanations
   from the specification. Use ExDoc to generate documentation. Support the
   developer's review of whether the examples represent the intended use cases
   and whether their expected results serve the intended purpose. Revise the
   specification when that review reveals ambiguity or missing requirements.

4. **Generate implementation from the refined specification.** Use dialogue
   with generative AI to generate and revise code (vibe coding). Keep the
   implementation consistent with the specification and usage examples.

5. **Verify the implementation using complementary methods.** Combine ExUnit
   tests, static analysis with Dialyzer, the Elixir compiler's type checking,
   and formal verification with Lynx. State the properties checked by each
   method and the assumptions and scope of its guarantees.

6. **Investigate problems and obtain developer direction.** When an issue,
   failed check, or diagnostic reveals a problem, first investigate its causes
   using the relevant source, specifications, configuration, and decision
   records. Report the evidence, causes, and impact, distinguishing confirmed
   findings from assumptions and unresolved questions. Ask the developer how
   to proceed and wait for direction before selecting or applying a corrective
   approach. Preserve the evidence; do not change specifications or add
   implementations merely to make a check pass. Following that direction,
   revisit the implementation, specification, or examples as appropriate.
   Update documentation and review its intended meaning when specifications
   change. Rerun the relevant checks when implementation changes, and record
   the response and results.

## Validation and Verification

Validation asks whether the specification fits the intended purpose.
Verification asks whether the implementation conforms to the specification.
Keep both activities visible throughout development. Distinguish completed
checks and checked proofs from work that is planned, skipped, or unavailable.

## Public Development Record

Keep source code, formal specifications, usage examples, documentation, relevant
code generation instructions, design decisions, verification conditions and
results, and revision history traceable to one another. Record decisions and
their rationale concisely so that others can review the development process,
repeat the checks, and discuss the specification and implementation.
