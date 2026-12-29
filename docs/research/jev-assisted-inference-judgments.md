# Jev-Assisted Judgments in MissingSig

Date: 2026-12-29.

Status: Research and proposed usage for developer review. No model invocation,
dependency installation, API change, or adoption decision is made by this note.

## Question and Project Context

Could Jev help MissingSig decide which type candidates, assumptions, or unresolved
questions to investigate? Examine its place in the judgment logic, alongside the
[RubyLemma techniques](rubylemma-techniques-for-inference-and-validation.md),
rather than treating it as another type checker.

MissingSig aims to infer candidate input and output types of undefined functions
from caller code without requiring implementations or mocks. Its current
`infer/2` remains a fixed-report development stub. The
[TypEr reuse decision](../decision/0005-reuse-typer-and-build-certified-missing-function-inference.md)
calls for certified processing of the missing capabilities; this note does not
change that direction. MissingSig must also uphold its obligation not to require
unspecified or undefined behavior from TypEr.

The useful distinction is between deciding **what to investigate next** and
establishing **what follows from the caller and explicit assumptions**. Jev may
help with the former and propose candidates for the latter. Its answers alone
do not establish an inferred contract.

## What Jev Provides

Here, Jev means TypeSafe's decision model. The Hex package `jev` is an Elixir
client for that model and compatible services, not a theorem prover. Official
documentation describes a state plus bounded questions: Choice selects among
named alternatives, Score evaluates an ordered rubric, and Noul returns a
yes/no probability. Choice and Score expose distributions and confidence.
Questions in one request are evaluated independently against the same state;
they are not a constraint-solving conversation. [J1, J2]

The inspected Elixir client offers `Jev.HTTP.post/3` for direct calls and a
`Jev.Server` integration for asynchronous OTP workflows. A GenServer is not
required for a future evaluation. Typed replies make dispatch convenient, but
the client's wire decoding establishes neither semantic correctness nor proof
validity. Compatible endpoints can use different models. [J3, J4]

Choice is a plausible fit for selecting a review category or one already-built
candidate. Score could rank cases using an explicit review-value rubric. Noul
could flag suspected ambiguity. These operations do not themselves construct
arbitrary Elixir typespecs, witnesses, or Lean proofs. Candidate construction
and checking would still need other processing.

## Concrete Discovery and Selection Example

Retain the existing caller as the review target:

```elixir
{:ok, product_ids} = EndOfLifeDate.list_product_ids()
product_id = "elixir"
true = product_id in product_ids
{:ok, data} = EndOfLifeDate.fetch_and_parse(product_id)
{:ok, data}
```

The following are proposed uses, not observed model responses. Each question
needs a finite rubric and an explicit scope such as normal completion of this
caller. The developer must review whether the questions serve the intended use.

| Decision opportunity | Possible Jev question | Permissible use of the answer and remaining obligation |
| --- | --- | --- |
| Choose the next review question | Which unresolved item most affects this scenario: collection representation, element constraints, input generalization, or insufficient context? | Prioritize a developer discussion. The chosen item does not settle the others. |
| Compare supplied type candidates | Which supplied candidate best matches the stated application intent? | Suggest a candidate for validation. Separately check its logical relationship to the caller; application preference and source entailment differ. |
| Prioritize distinguishing cases | How useful is this supplied case for exposing a difference between the remaining candidates? | Schedule case or solver work. A low score does not justify deleting a required case or declaring completeness. |
| Select an analysis route | Which of the explicitly supported analyses is likely to help with this unresolved constraint? | Suggest a route after its applicability conditions have been checked independently. Jev does not authorize an unjustified TypEr request. |
| Identify review-worthy assumptions | Does the proposed report appear to generalize beyond the observed argument? | Flag the report for examination. Mechanically identifiable generalizations should be recorded directly rather than outsourced to a model. |

For example, membership of `"elixir"` does not establish that every discovered
element is a string. A supplied list `["elixir", 123]` distinguishes that claim
from the caller's successful membership condition. A set containing the same
ID illustrates a representation question. An eager Jev preference for
`[String.t()]` cannot eliminate either alternative without another requirement.
Even agreement with the application's intended collection would be a design
choice, not a fact inferred from this source alone.

Likewise, an argument observed as `"elixir"` does not establish that every binary
is accepted by the undefined function. The current stub records the proposed
`binary()` generalization as an assumption. Jev could prioritize reviewing that
assumption, but cannot turn it into an implementation guarantee. The unconstrained
successful `data` payload also remains unconstrained by this caller; a familiar
EOL schema must not be inserted because the model recognizes the library name.

## Critical Comparison of Integration Options

| Option | Application value and caller effort | Assumptions, failure behavior, runtime and maintenance costs |
| --- | --- | --- |
| Deterministic constraint processing and developer review only | Directly handles syntax, matches, literal arguments, and explicit declarations. Keeps logical decisions inspectable. | Semantic prioritization remains manual; supporting additional language forms costs implementation work. Provides the baseline against which a model must show value. |
| General-purpose LLM proposes candidates and explanations | Can explore open-ended alternatives and explain assumptions for review. | Requires validation of generated syntax and meaning; explanations can repeat the same mistaken premise. More flexibility is not evidence of better ranking. |
| Jev classifies or ranks bounded review material | Structured choices and distributions can fit explicit decision points with less free-text handling. | Requires careful candidate sets, state selection, rubrics, evaluation, service handling, and version tracking. Forced-choice or confident mistakes can hide the useful alternative. |
| Jev guides search, while an independent checker accepts evidence | Could investigate promising candidates or obligations earlier without placing the heuristic in the logical acceptance rule. | Sound acceptance still depends on checker correctness, faithful extraction, and justified premises. Search timeouts can leave coverage incomplete; pruning needs a separate justification. Efficiency is unmeasured. |
| Jev confidence directly accepts a type or discharges an obligation | Produces a convenient immediate decision. | Does not meet the intended certified-evidence standard. A probability is not an entailment proof, and a preferred type need not preserve all caller-compatible alternatives. Unsuitable for that guarantee. |

The third and fourth options can be combined: classify an unresolved issue,
then schedule a supported search. They need not change the public `infer/2`
interface. A research harness would suffice to assess value before designing
runtime infrastructure. The present scope does not warrant a model dependency,
automatic contract approval, a general AI orchestration layer, or a new CI gate.

## Confidence, Errors, and Evidence Identity

TypeSafe defines Choice confidence as a transformation of the largest reported
probability and the number of options. It supplies no independent confirmation
when checked alongside that probability. Score confidence summarizes the spread
over ordered levels; a single expected score can conceal a split distribution.
Noul has no separate confidence field. None of these values establishes a
domain-specific correctness rate without evaluation. No threshold is chosen
here. [J2]

Include an insufficient-context route, but do not assume the model will select
it when appropriate. Independently evaluated questions can contradict one
another. Validate relevant reply fields and consistency before using a hint.
An invalid response, timeout, or unavailable service means a missing hint, not
an inconsistent caller or a disproved candidate. Continue an approved baseline
or report that the proposed search could not be completed.

The inspected client documents retries, transport errors, decoding errors, and
configuration errors. Planning must account for both error tuples and raised
configuration errors. Sending state to a hosted endpoint transmits that state;
hash-only telemetry does not change the request payload. Minimize supplied
source and contextual data without omitting information needed for the question.
Self-hosted compatible models trade that transmission for deployment costs and
require their own evaluation; they are not automatically a local copy of Jev.
[J4]

For a future experiment, retain the source identity, extracted constraints,
candidate set, question text and rubric, endpoint and concrete model identity,
reply distributions, downstream action, and independent checking result. A
mutable model alias or changed candidate set can change the decision. Replay of
a recorded reply checks orchestration reproducibility, not current model quality
or the correctness of the inferred types.

## Proposed Validation and Evaluation

Start with one decision: which already-identified uncertainty in Discovery and
Selection should be reviewed next? Prepare independently reviewed cases that
include mixed-element collections, sets, the literal/generalized-input distinction,
unconstrained payloads, irrelevant context, and insufficient evidence. An honest
expected result can be several acceptable review choices rather than one label.

Compare developer review and a simple deterministic priority rule with Jev on
held-out variants. Measure useful questions found within a fixed review budget,
missed important alternatives, developer corrections, high-confidence mistakes,
and additional latency, requests, retries, and cost. If ranking guides checked
search, record obligations actually checked and those left unexplored. Assess
calibration only for labels with independently justified reference judgments;
subjective review priority has no automatic ground truth.

Also test the future integration separately with recorded or synthetic replies:
unknown labels, contradictory hints, malformed distributions, service failures,
and changed source identities must not become accepted contracts. Such protocol
tests would not measure Jev's semantic ability. No harness, mock, test, or model
request is implemented by this note.

## Assessment and Open Questions

Jev is a plausible candidate for bounded semantic triage and for untrusted
guidance inside candidate search. It is less compelling where the decision is
already an exact syntactic or logical check. The useful hypothesis is reduced
review or search effort while preserving independently checked acceptance and
visible uncertainty. No accuracy, calibration, or efficiency gain has been
established for MissingSig.

Developer review should settle whether selecting the next question is useful,
which missed alternatives are unacceptable, and what baseline and evaluation
budget justify a trial. Choosing a backend or relying on a score remains a
separate decision. Earlier research, implementation, tests, dependencies, and
verification claims are preserved.

## Sources and Investigation Record

Consulted on 2026-12-29:

- **J1.** [TypeSafe introduction](https://docs.typesafe.ai/introduction): question primitives, independent evaluation, and decomposition into bounded decisions.
- **J2.** [TypeSafe confidence](https://docs.typesafe.ai/confidence): probability distributions, confidence definitions, and domain-dependent thresholds.
- **J3.** [Hex `jev` 0.2.3](https://hex.pm/packages/jev/0.2.3): the Elixir client and package identity. The Hex API reported 0.2.3 as the latest stable release at inspection.
- **J4.** [Published 0.2.3 source archive](https://repo.hex.pm/tarballs/jev-0.2.3.tar): inspected `lib/jev/http.ex`, `lib/jev/wire.ex`, `lib/jev/score.ex`, `guides/usage/questions.md`, and `mix.exs`. Archive SHA-256: `64b666e557c0e9d9eadc3adb3b3c3280ca33bd861e47c053ab15552bf5ea7db7`.

The source archive was read without installing or executing the package. These
sources establish available interfaces and documented behavior, not demonstrated
quality on MissingSig's tasks. Elixir and Mix are unavailable in this writing
environment, so no compilation, `mix docs`, or runtime experiment was performed.
