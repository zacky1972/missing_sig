# Assessing SpecBound's API for MissingSig's TypEr Usage Obligation

Date: 2026-12-29.

Status: Research and proposed usage for developer validation. No integration,
dependency, API revision, enforcement mechanism, or proof is implemented here.

## Conclusion

**For using SpecBound as an unchanged development stub while making the current
MissingSig tests pass, no additional SpecBound implementation is required by
those tests.** MissingSig still needs to distinguish its two acceptance inputs.
The existing tests do not assert a SpecBound invocation or verification outcome;
passing them would not establish integration or the library-usage obligation.
The narrower test question is assessed explicitly below.

**The current source-plus-contract API is a suitable starting point for this
purpose, but the current stub and its example reports cannot establish the
required verification result.** It can express a request about the actual TypEr
caller and illustrate useful incomplete and declaration-mismatch reports. Before
using it as evidence of compliance, clarify the checked claim, admissible initial
conditions, scope and coverage, evidence identity, and the meaning of a successful
result. These are user-visible contract questions, not a request to design a
verification engine now.

Installing SpecBound and obtaining `{:ok, report}` would establish neither the
MissingSig obligation nor completed formal verification. The current reports
explicitly say that verification was not performed. For that verification goal,
the appropriate next review
is a small useful positive claim, alongside cases that must remain incomplete,
using the existing API shape where possible. This is a research recommendation;
it does not select or change the projects' APIs or earlier decisions.

## Purpose and Evidence Reviewed

[Decision 0010](../decision/0010-missingsig-must-not-require-unspecified-or-undefined-typer-behavior.md)
requires MissingSig to uphold the specification that it must not require
unspecified or undefined behavior from TypEr.
[Decision 0011](../decision/0011-separate-external-library-contract-verification-into-specbound.md)
separates the reusable framework into SpecBound and retains MissingSig's
responsibility for its own processing and its application-specific connection
to the external contract.

This assessment uses:

- MissingSig `dev` commit `bea1e7676a887976ca787de8aee4818a218f662a4d30dac6c7a855fbc1377aa0`, including the actual [TypEr prototype][M1], [documentary contract policy](documentation-based-typer-contract.md), and [earlier client-perspective proposal](specbound-client-perspective-specification-proposal.md).
- SpecBound `main` commit `3752100860665db3f91270b2ca69efbe3ae9168632fedf2078e412ff169c5f4d`, including its [API and TypEr cases][S1], [stub][S2], [eight acceptance cases][S3], and [contract fixture][S4].

Byte comparison confirmed that SpecBound's `typer_probe.ex.txt` fixture equals
MissingSig's actual prototype at these revisions. Their SHA-256 is
`8b8e47fb39d7bea3f8bf154e6bb5ee391e198ff81be727a55797e5093aa9e3a5`.
The example therefore already targets the relevant caller, rather than a
different illustration. This identity does not establish a source/model proof
connection or coverage of the rest of MissingSig.

The current `MissingSig.infer/2` remains a fixed-report stub and does not use
SpecBound. This note assesses a proposed use; it does not describe an existing
dependency or an integrated verification workflow.

## Intended Inputs and Current Stub Behavior

The current proposal is:

```elixir
SpecBound.check(source,
  entrypoint: {MissingSig.Prototypes.TypErProbe, :run, 3},
  target: {:typer_core, :run, 1},
  contract: contract
)
```

`source` is Elixir source text. `contract` is documentary text, not already a
checked Lean contract. The outer return type is currently declared as
`{:ok, map()} | {:error, :invalid_request}`. The distinction between the intended
meaning of these inputs and the implementation is material:

| Input | Why it fits MissingSig's intended use | What the current stub does |
| --- | --- | --- |
| Actual caller source | Retains how arguments are produced and how the external operation is used. Does not require running TypEr to obtain an assessment. | Searches for fixed substrings; does not parse or analyze the source. |
| `entrypoint` | Identifies the client operation whose behavior should be examined. | Requires the key to exist; does not resolve or validate its value. |
| `target` | Identifies the external API under consideration. | Requires the key and echoes its value in the report; does not resolve target calls. |
| `contract` | Supplies the public statements and declarations from which obligations should be justified. | Requires the key; ignores the value's content and does not formalize or check it. |

For example, changing only the contract to an empty string would not change the
selected report. Replacing the entrypoint would not direct analysis elsewhere.
Matching text in comments can also affect the response. These consequences
follow from source inspection, not new executed experiments. They characterize
the expressly authorized stub; they are not accepted semantics for a verifier
or an instruction to fix it during this research.

## Proposed Usage and Expected Current Response

The following is a review example, not a command currently usable in MissingSig
without further setup. Assume `spec_bound_checkout` names a separate checkout of
the reviewed SpecBound revision and its module has been made available in an
evaluation environment. MissingSig has no SpecBound dependency installed.

```elixir
source = File.read!("docs/research/prototypes/typer_probe.ex")

contract =
  File.read!(
    Path.join(spec_bound_checkout, "test/fixtures/missing_sig/typer_contract.md")
  )

{:ok, report} =
  SpecBound.check(source,
    entrypoint: {MissingSig.Prototypes.TypErProbe, :run, 3},
    target: {:typer_core, :run, 1},
    contract: contract
  )
```

From the current stub's branches, this source is expected to produce:

```elixir
{:ok,
 %{
   target: {:typer_core, :run, 1},
   scope: :selected_external_call,
   status: :incomplete,
   issues: [
     :environment_not_established,
     :behavioral_contract_incomplete,
     :source_model_connection_unestablished
   ],
   evidence: :development_stub,
   verification: :not_performed
 }}
```

This is an expected replay result derived from the implementation, not captured
output from a new invocation. It correctly illustrates withholding the full
claim. It does not demonstrate that the three gaps were discovered by analysis.
The outer `:ok` means a report was produced; it is not verification success or
permission to make a TypEr request.

## Fit of the Existing Input/Output Cases

The reviewed tests contain T01--T08. Every returned report includes
`:development_stub` and `:not_performed`; declaration-mismatch reports are also
unverified example assessments.

| Existing case | Expected stub response | Contribution to the intended use and remaining limit |
| --- | --- | --- |
| T01: original prototype | Incomplete with the three gaps above. | Makes missing evidence visible; does not establish the full obligation or any positive subclaim. |
| T02: `mode: :unknown_mode` | Declaration mismatch at `mode`. | Illustrates a discrepancy against reviewed alternatives. Does not establish runtime behavior or a general definition of undefined behavior. |
| T03: missing `mode` | Declaration mismatch for the required field. | Illustrates a declaration obligation; does not establish the external API's failure response. |
| T04: `files: 42` | Declaration mismatch at `files`. | Useful structural case; does not check how real generated filenames satisfy the relevant contract. |
| T05: match `{:ok, _types}` against the external return | Normal-return declaration mismatch. | Preserves the distinction between declared normal `:ok` and a structured inference report. Says nothing by itself about exceptions or termination. |
| T06: `files: []` | Incomplete with `:empty_target_scope_unresolved`. | Exposes useful-scope concerns without declaring an empty list outside the list type. Does not make every empty-target call forbidden. |
| T07: unestablished literal PLT path | Incomplete environmental justification. | Distinguishes a filename from evidence about the environment; does not observe a missing file or prove a particular environmental requirement. |
| T08: malformed checking request | `{:error, :invalid_request}` for the tested malformed shapes. | Separates SpecBound request errors from findings about TypEr. Does not exhaustively validate option contents. |

These examples are useful for validating the report interface. They do not
include a checked positive result, a proved subclaim with an incomplete overall
claim, or a complete account of checker failure and unsupported source. The
stub's first matching branch selects one fixed response; it does not collect
all applicable findings or establish coverage.

## Sufficiency as a Stub for the Current MissingSig Tests

The developer additionally asks whether the current SpecBound stub is sufficient
when the immediate goal is to pass the minimum cases already defined in
MissingSig. This is a narrower question than establishing the formal obligation.
Inspection of the pinned MissingSig tests gives the following requirements:

| MissingSig acceptance input | Assertions currently required | Relevance of SpecBound's current output |
| --- | --- | --- |
| Discovery and Selection source | Five tests check the two typespec strings, membership condition, recorded input generalization, and normal-completion scope. | These assertions concern MissingSig's inference report. They do not consume or assert a SpecBound result. The existing MissingSig fixed report supplies these expected values. |
| TypEr prototype source | One control test requires `{:ok, report}` with `report.specs == %{}` because this source uses implemented library functions rather than the undefined EndOfLifeDate API. | SpecBound's incomplete report neither establishes nor prevents this expected absence of candidates. MissingSig must keep the unrelated EndOfLifeDate report from leaking into this case. |

The test sources are [Discovery and Selection][M2] and the [TypEr control][M3].
The latter is explicitly recorded as an expected RED case against the current
fixed MissingSig stub. Inspection predicts that mismatch because `infer/2`
ignores its input and always returns the nonempty EndOfLifeDate `specs` map.
No new test run was performed here.

**Component-level answer:** SpecBound can remain unchanged as a stub for this
immediate scope. MissingSig needs the distinction between these inputs and their
expected reports. A deliberately case-specific MissingSig stub could satisfy
the existing assertions; that would remain report replay, not implemented
general inference. This research does not implement such a change or select it
as the inference method.

**Integration-evidence answer:** passing the existing tests would not show that
MissingSig uses SpecBound at all. None asserts that `check/2` is invoked, which
source and contract are supplied, or how its incomplete report is handled. The
new integration requirement therefore needs its own reviewed usage example and
expected interaction, in addition to preserving the existing tests.

For that interaction, `status: :incomplete` with `verification: :not_performed`
must retain its meaning. It is not an inferred empty candidate set, a proved
client violation, or completed verification. The current tests do not require
SpecBound to return a positive verification result. Blocking all MissingSig
processing until such a result is available would be an additional policy, not
a requirement imposed by those tests.

The subject given to SpecBound would be MissingSig's relevant TypEr-using client,
such as the prototype. It should not mechanically be every source string passed
to `MissingSig.infer/2`: the Discovery and Selection caller, for example, does
not itself contain the selected TypEr call. These are different analysis subjects.
The current substring stub does not resolve that distinction for its caller.

Accordingly, the limitations elsewhere in this note concern the path to a
meaningful formal guarantee. They are not prerequisites for letting SpecBound
remain a development stub while refining MissingSig's minimal reports.

## User-Visible Gaps Before It Can Establish the Purpose

| Question the developer needs answered | What the current proposal supplies | What needs specification or review |
| --- | --- | --- |
| Which property was checked? | Entrypoint, target, and selected-call scope. | An explicit claim or a precisely defined default: structural conformance, call admissibility, continuation behavior, and the full obligation are different claims. |
| Under which initial conditions? | Source text, with no defined proof meaning for its parameters. | How conditions on `source_path`, `plt_path`, `output_directory`, and relevant external state are expressed and justified. State conditional guarantees as conditional. |
| Which actual code and paths are covered? | One source string and a target function identity. | The relevant source/model connection, call sites, dependency scope, and uncovered paths. One selected-call claim must not silently become a claim about all MissingSig. |
| What contract authorizes the conclusions? | A documentary string containing version information and known gaps. | Reviewed clause interpretations, version identity, permitted uncertainty, and the connection to a formal contract. A plausible interpretation is not a documented guarantee. |
| What establishes a positive result? | Fixed incomplete or declaration-mismatch examples. | The meaning of checked obligations, remaining obligations, assumptions, and evidence supporting any successful claim. No positive verification branch currently exists. |
| Can the result be reused after changes? | A target identifier, but no defined report binding to all relevant inputs. | Applicability to the selected source, contract, external-library version, and checking evidence. Stale success must not carry over automatically. |
| What does unsuccessful checking mean? | Invalid-request examples and fixed incomplete reports. | Distinguish unsupported source, unavailable tools, unresolved proofs, established mismatches, and established violations at the appropriate evidence level. |

These gaps concern meaning and reviewable evidence. They do not demonstrate
that `check/2` needs a new arity, prescribed bundle directories, a particular map
layout, or a new execution architecture. The broad keyword and map types could
accommodate richer information, but their flexibility does not specify that
information's meaning. Decide the minimum useful input/output contract before
choosing its representation.

## Applying the Scope to the Real Prototype

The wrapper compiles a source file, obtains Erlang forms, writes generated
`.erl` files, converts paths, and passes the resulting filename list and PLT
path to TypEr. Seeing `mode: :show` in the source can support a useful small
structural claim only after the actual call site and source connection have
been established. It cannot establish the behavioral and environmental parts
of the complete obligation.

The review must distinguish requirements actually justified by the selected
contract from plausible operational expectations. Do not silently add universal
nonemptiness, successful termination, or a particular output grammar. File and
PLT facts required by a reviewed contract need an explicit scope and justification;
source-level path construction alone does not establish them.

Failures before reaching TypEr also matter to the scope: a failing file write
may prevent this external call altogether. That does not establish a TypEr
usage violation on that path, nor justify ignoring other paths that do reach
it. The requested obligation is not automatically a claim that all preparation
or TypEr execution always succeeds.

The current prototype prints TypEr's analysis rather than parsing a structured
inference result. If future MissingSig code consumes that output, its reliance
on output meaning and any grammar must be reviewed separately. The current
`:selected_external_call` examples cannot silently cover that future continuation.
Likewise, a documented permitted choice must not be converted into a forbidden
invocation solely because its outcome is not unique.

## Critical Comparison of Ways Forward

| Option | Usability and contribution to MissingSig | Assumptions, failure behavior, and cost |
| --- | --- | --- |
| Use the existing stub only to review requests and example reports | Immediately supports discussion of the real caller and incomplete evidence. Low setup burden in a separate evaluation. | Establishes no compliance. Integration work would still only connect a replay mechanism, not a verifier. Suitable for interface validation alone. |
| Refine claims and evidence semantics while retaining the source-oriented API | Keeps the already relevant input interaction and can express a bounded useful claim before the full obligation. | Requires reviewed positive and incomplete cases, source connection, and eventual checked evidence. Broader analysis may remain unsupported. Recommended next specification work, not an implementation decision. |
| Require explicit client, contract, and proof bundles now | Makes manually supplied proof material and provenance more prominent, as explored in the earlier proposal. | Increases preparation and version-coordination effort, fixes organization prematurely, and still needs source correspondence. Keep as an alternative if concrete usage cannot be expressed adequately otherwise. |
| Introduce a runtime wrapper that calls the current checker before TypEr | Resembles a familiar dynamic guard and can illustrate control flow. | `{:ok, report}` includes incomplete results, and the stub performs no verification. Runtime checks on executed inputs do not establish the requested formal claim over relevant client behavior. Adds runtime failure and latency concerns; not justified by the present examples. |

The second option is the strongest direction for further validation. It does
not require building a general verifier or formalizing all of TypEr at once.
The first remains a legitimate way to review that direction. Neither requires
installing SpecBound into MissingSig's runtime during this research. Development,
CI, and runtime placement remain separate workflow choices, not consequences of
the API's callable Elixir form.

## Proposed Additional Cases for Developer Validation

The following are proposed requirements discussions, not new automated tests or
claimed current responses. Result names and representation remain open.

| Situation | Expected meaning to review |
| --- | --- |
| Evidence establishes the actual call's declared mode and selected structural constraints, but not the full behavioral contract. | Report the precise proved subclaim and an incomplete overall result. State its source connection and premises. |
| A complete set of obligations for an explicitly bounded claim has checked evidence under reviewed conditions. | Identify that exact claim, coverage, assumptions, and checked evidence. Do not imply TypEr implementation conformance or coverage of the entire MissingSig project. |
| A required premise is asserted without justification. | Keep the premise visible and distinguish a conditional theorem from establishing that premise. Do not count the asserted premise as checked evidence. |
| No selected call is found, or a construct prevents analysis. | Distinguish justified call absence from extraction failure or unsupported coverage. An empty obligation list alone is not success. |
| Source, target version, or contract differs from the identities used for prior evidence. | Require applicability to be re-established; do not reuse a stale positive result automatically. |
| Proof checking fails or cannot run. | Expose checking failure or unresolved work. Do not report a proved violation without appropriate evidence. |
| A future caller relies on undocumented printed-output meaning. | Keep the unsupported guarantee and its impact visible. A successful TypEr run cannot turn that observation into a normative contract. |

Review one small positive claim and its neighboring incomplete cases first.
The present research does not approve any of these as stable API contracts,
create proofs, or select a complete enforcement mechanism for decision 0010.

## Investigation and Change Record

Inspected the pinned source, fixtures, acceptance tests, and decision/research
records; compared the source fixture byte for byte; and reviewed each stub branch
against the proposed cases. No SpecBound invocation, TypEr execution, test suite,
or Lean proof was run for this assessment. Current-response examples are derived
from source inspection. Earlier published execution records remain earlier
evidence, not new results of this investigation.

This addition changes research documentation and its ExDoc registration only.
MissingSig and SpecBound implementations, tests, dependencies, earlier decisions,
and prior research are preserved. Elixir and Mix are unavailable in this writing
environment, so `mix docs` was not run.

## Subsequent Developer Direction

[Decision 0012](../decision/0012-use-unchanged-specbound-and-formalize-missingsig-additions.md)
records the direction to keep SpecBound unchanged and replace MissingSig's
implementation for the existing test cases with one that uses SpecBound. The
focus is the additional code required on the MissingSig side. The next work is
to consider formalizing that code's specification before implementation.

Identify the responsibilities supplied by SpecBound and those still required
locally: request preparation, interpretation of the checking report, and the
MissingSig-specific processing needed to produce the expected inference reports.
These are responsibilities to specify, not a selected internal architecture.
The current SpecBound report contains no inferred `specs` map, so its result
alone cannot supply either of MissingSig's expected reports.

The direction changes the next development step. It does not turn the current
stub into a verifier, replace the existing test expectations, or discharge the
full obligation in decision 0010. No implementation or test is changed here.

[M1]: https://github.com/zacky1972/missing_sig/blob/bea1e7676a887976ca787de8aee4818a218f662a4d30dac6c7a855fbc1377aa0/docs/research/prototypes/typer_probe.ex
[M2]: https://github.com/zacky1972/missing_sig/blob/bea1e7676a887976ca787de8aee4818a218f662a4d30dac6c7a855fbc1377aa0/test/missing_sig/infer_discovery_and_selection_test.exs
[M3]: https://github.com/zacky1972/missing_sig/blob/bea1e7676a887976ca787de8aee4818a218f662a4d30dac6c7a855fbc1377aa0/test/missing_sig/infer_typer_probe_test.exs
[S1]: https://github.com/zacky1972/spec_bound/blob/3752100860665db3f91270b2ca69efbe3ae9168632fedf2078e412ff169c5f4d/docs/research/api-and-typer-input-output-cases.md
[S2]: https://github.com/zacky1972/spec_bound/blob/3752100860665db3f91270b2ca69efbe3ae9168632fedf2078e412ff169c5f4d/lib/spec_bound.ex
[S3]: https://github.com/zacky1972/spec_bound/blob/3752100860665db3f91270b2ca69efbe3ae9168632fedf2078e412ff169c5f4d/test/spec_bound/check_typer_call_test.exs
[S4]: https://github.com/zacky1972/spec_bound/blob/3752100860665db3f91270b2ca69efbe3ae9168632fedf2078e412ff169c5f4d/test/fixtures/missing_sig/typer_contract.md
