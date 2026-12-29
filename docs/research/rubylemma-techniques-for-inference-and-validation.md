# RubyLemma Techniques for MissingSig Inference and Specification Validation

Date: 2026-12-29.

Status: Research and design options. No inference algorithm, new API, dependency,
tool adoption, model translation, or proof is implemented by this note.

## Purpose and Two Application Levels

Consider both how MissingSig could be developed with a RubyLemma-like tool and
which techniques used inside RubyLemma could inform MissingSig's processing.
The reverse direction, deriving cases from AI-generated Lean specifications,
is part of the proposal. This is broader than borrowing a development-process
slogan or merely retaining several type candidates.

The existing [architectural decision](../decision/0005-reuse-typer-and-build-certified-missing-function-inference.md)
selects TypEr reuse and certified processing for the missing capabilities.
Preserve that direction and the existing requirement that undefined callees
need neither implementations nor mocks. Candidate interpretation must remain
about the analyzed caller's requirements, with assumptions and unknowns visible.

| Level | Intended application | Review question |
| --- | --- | --- |
| MissingSig's own specification and development | Use examples, formal descriptions, and generated cases to refine what the inference API should report. | Does the proposed report answer the developer's actual question? |
| MissingSig's inference processing | Adapt extraction, constrained candidate representations, candidate-set reasoning, and distinguishing-case search. | What does the caller constrain, and what was added by generalization? |
| Certification of the processing | Relate the implemented transformations and reports to their formal interpretation. | Which correctness claim is proved, with which imported facts and assumptions? |

## Sources and Observed Maturity

The investigation read RubyLemma source at commit
`415f583d81b16fcb8185e1ba1e2969c956b95342`, including its expectation extractor,
candidate generator, OGIS implementation, CEGIS loop, and a related Lean module.
The source contains the mechanisms summarized below; none was executed here.
Comments or checked-result labels in an upstream repository are not an independent
reproduction of its proofs. [R1--R6]

MissingSig's inspected implementation of `infer/2` still returns a fixed report.
The repository baseline is commit
`de655fef26190051c49e398fb28dcbf71aea650942e780e1ed610833c7d640c1`.
Its [acceptance tests](https://github.com/zacky1972/missing_sig/blob/de655fef26190051c49e398fb28dcbf71aea650942e780e1ed610833c7d640c1/test/missing_sig/infer_discovery_and_selection_test.exs)
capture proposed output, not working inference. Do not mine that fixed return
value as independent evidence of the intended algorithm. These examples are
research proposals, not new tests or observed results.

## Techniques Present in RubyLemma and Possible Transfer

| Technique | Source-level observation | MissingSig application and cost |
| --- | --- | --- |
| AST extraction and explicit intermediate evidence | Prism-based extraction retains expectations separately from runtime observations and records unsupported cases. [R1] | Use an Elixir frontend for supported syntax and preserve call sites, matches, uses, and source locations as explicit constraints. Ruby's parser cannot simply be reused for Elixir. Extraction fidelity becomes a correctness obligation. |
| Restricted candidate expressions and structured proposals | The candidate generator validates structured candidates, distinguishes their origins, and rejects selected tautological or example-enumerating forms. [R2] | Restrict the initial type/constraint language and distinguish observed facts from proposed generalizations. Heuristic rejection is not a proof of usefulness or completeness. |
| Version-space reasoning | Candidates consistent with available examples can be retained and narrowed by additional observations. [R3, R4] | Preserve alternatives compatible with caller constraints. A unique survivor is unique only within the represented candidate family. |
| Distinguishing-case search and OGIS/CEGIS | The discount path uses a preferred witness and bounded enumeration; another path invokes a distinguisher and records Z3 metadata while feeding runtime observations into synthesis. [R3, R4] | Search for additional caller/value cases that distinguish candidate interpretations. Replace a runtime oracle for absent functions with justified model reasoning, developer answers, or new reviewed callers. |
| Generated Lean obligations and proof checking | The generator emits Lean statements for candidate consistency or disagreement, runs Lean, and inspects theorem dependencies. [R2, R5] | Check candidate-to-constraint claims and later correctness of inference rules. A witness certificate and a universal soundness theorem are different deliverables. |
| Evidence identity and failure status | Source digests, execution status, unknown cases, and approval state are explicit in the inspected paths. [R1--R4] | Bind a report to source, entrypoint, assumptions, tool versions, and proof scope. An empty or unsupported analysis must not become success. |

These are adaptation options, not a proposal to import RubyLemma's whole stack.
The inference frontend, candidate meaning, and external TypEr boundary remain
MissingSig-specific.

## Applying the Techniques to Discovery and Selection

The existing fixture has this relevant sequence:

```elixir
{:ok, product_ids} = EndOfLifeDate.list_product_ids()
product_id = "elixir"
true = product_id in product_ids
{:ok, data} = EndOfLifeDate.fetch_and_parse(product_id)
{:ok, data}
```

Examine candidate interpretations against this caller, not an invented callee
implementation:

| Question | Distinguishing material | Meaning and limit |
| --- | --- | --- |
| Does membership require a list rather than a set? | Compare proposed replies containing `["elixir"]` and `MapSet.new(["elixir"])`. | Both can satisfy this membership use. The caller alone does not choose the public collection representation. |
| Must all returned elements be strings? | Consider `["elixir", 123]` as a synthetic reply. | The membership condition can still hold. An all-string requirement needs additional evidence or must be labeled as an assumption. |
| Is a broader argument domain established? | Compare an argument restricted to the observed value `"elixir"` with a candidate generalized to binaries, and ask about a new value such as `"erlang"`. | The original use site does not establish every argument that an absent implementation accepts. A developer's intended contract is additional specification evidence. |
| Does an unsuccessful continuation prove an invalid library result? | Consider a reply without `"elixir"` or an error tuple. | It does not satisfy this sketch's successful continuation. It is not thereby forbidden by every possible library contract. |

The established EndOfLifeDate MapSet design is a domain decision supplied to the
analysis as such, not something this caller or a candidate-ranking algorithm
can retrospectively claim to have inferred.

Realization matters. A symbolic distinguishing value must be representable by
the selected Elixir semantics. For example, a model that treats every collection
as an interchangeable mathematical set loses order, duplicates, evaluation,
and protocol behavior. A solver witness in that model is not automatically a
counterexample to an Elixir caller.

## Using Bidirectional Validation to Develop MissingSig Itself

Start from independently reviewed caller/report pairs. Derive an initial formal
description of the inference contract, then ask what other caller examples and
reports that description permits or requires. Review those cases before generating
the corresponding implementation. This supports AGENTS.md's validation step.

Possible review cases include a caller imposing only membership, a caller that
also performs string operations on every element, a caller matching an error
branch, and a caller with an unconstrained payload. Expected reports should be
reviewed separately; this note does not prescribe their exact API representation.

The reverse tool must distinguish generating a syntactically valid source from
showing that its expected report follows from the Lean specification. For
supported formal fragments, each generated caller/report case could carry a
checked justification. Uninterpreted operations and missing source/model links
must remain explicit.

The independence of review evidence is essential. Deriving a contract from a
stub and generating tests from the same contract can make both agree without
establishing the intended inference behavior. Hold out reviewed callers that
were not used to construct a candidate; success on them is useful evidence,
but remains finite-case evidence.

## Certification Targets and Trust Boundaries

Useful claims to specify before proving include:

- The supported source construct is represented faithfully by its extracted
  constraints, or the extraction limitations are reported.
- Reported candidates and conditions have the stated relationship to those
  constraints under the selected caller semantics.
- Generalizations are not silently promoted into observed facts.
- Imported TypEr information and transformations are identified, with their
  trust assumptions or separate checking evidence.

Do not replace these claims with the stronger, unjustified assertion that a
caller determines the complete behavior of an undefined function. Distinguish
requirements for normal completion from actual return types, total correctness,
and behavior on unobserved arguments. Define the intended soundness and any
completeness claim before selecting a proof architecture.

The developer's requirement that MissingSig must not require unspecified or
undefined behavior from TypEr remains in force. A synthesis loop must not issue
exploratory TypEr requests outside the justified contract merely to obtain an
oracle answer. SpecBound is intended to address the reusable client-contract
verification question; it does not certify TypEr's implementation by itself.

## PropWise and Alloy as Complementary Options

PropWise can suggest properties from meaningful implemented transformations,
using AST patterns and a curated law table. It cannot recover absent callees'
semantics from their names, and a wrapper does not automatically inherit laws
of operations it calls. Purity, applicable domains, and composition need review.
Candidate ranking is not a soundness certificate. [P1]

Alloy could explore a small relation between caller constraints, candidate
interpretations, and allowed reports. `run` can expose surprising permitted
reports; `check` can find a mismatch with an independently stated assertion.
This can assist validation before the inference engine exists. [A1]

An Alloy result concerns its relational model and recorded scope. It is not
evidence about an AI-generated Lean definition until their correspondence is
justified. Keeping a small manually reviewed exploration model may be cheaper
than implementing a general Lean-to-Alloy translator, but it creates a second
artifact to maintain. No backend is selected here.

## Critical Comparison and a Bounded Next Investigation

| Option | Benefit | Cost and limitation |
| --- | --- | --- |
| Manual review with existing acceptance cases | Immediate and low setup cost. | Can miss alternative interpretations and boundary cases; retain as a baseline. |
| Use PropWise after implementing meaningful processing | Reuses property suggestions and PBT tooling. | Comes too late to validate all pre-implementation inference semantics and is heuristic. |
| Adapt restricted candidate generation and distinguishing-case search | Directly addresses additional assumptions and non-unique interpretations. | Requires explicit semantics, supported candidate families, realization checks, and review effort. |
| Use Alloy before implementing the inference engine | Can expose underconstraint and vacuous report rules in a small model. | Adds a modeling language and a correspondence obligation; bounded checking is not general certification. |
| Build a shared bidirectional facility such as hypothetical ExLemma | Could serve both MissingSig and SpecBound. | Risks a new frontend, language, solver, and proof infrastructure before the useful subset is established. |

A useful first comparison would take one ambiguity from the table above,
describe expected caller/report pairs independently, and compare manual review
with a small candidate-and-witness exercise. Assess the usefulness of the new
review question, semantic fidelity, unsupported cases, and effort. No measured
efficiency gain or adoption decision is claimed.

Defer arbitrary Elixir/Lean support, unrestricted synthesis, automatic approval
of intended contracts, and a complete replacement for TypEr. This research does
not add implementation, mocks, tests, dependencies, or new decision records.

## Evidence and Documentation Checks

The work consisted of source/document review and proposed cases. No RubyLemma,
PropWise, Alloy, TypEr, Lean, or MissingSig analysis was executed for this note.
Examples are hypothetical; certificate and solver outcomes remain unobserved.

The note is appended to `research_order` in `mix.exs`. Local links and registration
were checked statically. Elixir/Mix is unavailable in the current execution
environment, so `mix docs --warnings-as-errors` was not run for this delivery.

## Sources

Consulted on 2026-12-29. RubyLemma source links pin the inspected revision.

- **R1:** [Expectation extractor](https://github.com/stockedge/RubyLemma/blob/415f583d81b16fcb8185e1ba1e2969c956b95342/lib/rails_formal/rspec_expectation_extractor.rb).
- **R2:** [Structured candidate generator and Lean obligations](https://github.com/stockedge/RubyLemma/blob/415f583d81b16fcb8185e1ba1e2969c956b95342/lib/rails_formal/spec_candidate_generator.rb).
- **R3:** [OGIS candidate proposal, filtering, and finite witness search](https://github.com/stockedge/RubyLemma/blob/415f583d81b16fcb8185e1ba1e2969c956b95342/lib/rails_formal/ogis_llm_subsumption.rb).
- **R4:** [Version-space CEGIS runtime loop](https://github.com/stockedge/RubyLemma/blob/415f583d81b16fcb8185e1ba1e2969c956b95342/lib/rails_formal/version_space_cegis.rb).
- **R5:** [Related Lean formalization](https://github.com/stockedge/RubyLemma/blob/415f583d81b16fcb8185e1ba1e2969c956b95342/Rails/OgisLlmSubsumption.lean).
- **R6:** [RubyLemma README and evidence boundaries](https://github.com/stockedge/RubyLemma/blob/415f583d81b16fcb8185e1ba1e2969c956b95342/README.md).
- **P1:** [PropWise 0.5.0 package archive](https://repo.hex.pm/tarballs/propwise-0.5.0.tar), previously inspected without execution; README, parser, pattern detector, law table, and public module.
- **A1:** [Alloy purpose](https://alloytools.org/about), [scoped checks](https://alloytools.org/tutorials/online/sidenote-format-check.html), and [Alloy 6 analysis modes](https://alloytools.org/alloy6.html).
- **Context:** EndOfLifeDate's [bidirectional-validation survey](https://github.com/zacky1972/end_of_life_date/blob/main/docs/research/exlemma-rubylemma-propwise-and-hex-survey.md) and [Alloy workflow research](https://github.com/zacky1972/end_of_life_date/blob/main/docs/research/alloy-first-specification-validation-workflow.md), confirmed present on that branch at the check date.
