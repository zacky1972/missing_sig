# Formalizing TypEr's Public Documentation as a Conservative Contract

Date: 2026-12-28.

Status: Documentation review and design comparison. The developer selected
option 1 below: public documentation only, with conservative treatment of
API-specific and unspecified matters. Lean definitions and proofs are pending.

## Purpose and Boundary

[Decision 0007](../decision/0007-do-not-use-lynx-to-specify-typer-core.md)
rejects using Lynx to obtain the formal specification of `typer_core`.
The next question is whether public documentation can supply the basis for
a manually written Lean contract describing the external TypEr component.

This approach formalizes documented behavior. A theorem about that contract
would not, by itself, prove that the installed TypEr implementation conforms
to it. MissingSig's guarantees must state their dependence on the external
contract and any unresolved connection to the actual invocation.

The normative basis selected here is **public documentation only**. Earlier
typespec retrieval and implementation probes remain useful historical evidence,
but their observations are not silently promoted into additional guarantees
in this contract.

## Public Documentation Reviewed

The official pages consulted on 2026-12-28 displayed OTP 29.2.1 and Dialyzer
6.1. Record the page, section, stated version, and interpretation for each
formalized clause; unversioned URLs may change later.

| Source | Section or entry | Documented information relevant to the contract |
| --- | --- | --- |
| [TypEr command reference](https://www.erlang.org/doc/apps/dialyzer/typer_cmd.html) | Using TypEr, `--show` | Displays function specifications on standard output; this is the default command mode. |
| Same reference | `--plt` | Selects a specified PLT instead of the default. |
| Same reference | `-T` | Uses supplied specifications as trusted information when producing specifications for the remaining files. |
| Same reference | `--show-exported` | Restricts output to exported functions and describes alphabetical ordering for that mode. |
| [Dialyzer guide](https://www.erlang.org/doc/apps/dialyzer/dialyzer_chapter.html) | The Persistent Lookup Table | Describes the PLT as stored analysis information used by later analyses. |
| Same guide | Dialyzer's Model of Analysis | Describes specification use and limitations of discrepancy detection. It does not justify treating a clean result as proof that every bug is absent. |
| [OTP 25 release notes](https://www.erlang.org/docs/25/apps/dialyzer/notes.html) | Introduction of `typer_core` | Identifies an Erlang API for running TypEr. This does not provide a complete API behavioral contract. |

The first source primarily documents the command-line interface. Its statements
must not automatically be treated as a complete specification of the option
map, callbacks, return values, or failures of `{ :typer_core, :run, 1 }`.
Likewise, the Dialyzer guide supplies relevant context, not permission to
transfer every Dialyzer behavior to every TypEr API operation.

## Design Options

| Option | Benefit | Limitation or cost |
| --- | --- | --- |
| 1. Formalize public documentation only | Keeps the contract traceable to published statements and avoids tying guarantees to undocumented implementation details. Selected by the developer. | API-specific behavior, exact formats, and other gaps may remain unspecified. Useful guarantees can consequently be limited or conditional. |
| 2. Combine public documentation with retrieved typespecs | Adds structural input/output information and helps describe concrete API calls. | Typespecs do not supply full behavior; their normative role and compatibility with the documented interface require additional interpretation. Not selected as the basis of this contract. |
| 3. Add targeted implementation-source checks to documentation and typespecs | Helps relate CLI options to the concrete API and expose failure paths. | Risks turning version-specific observations into contractual guarantees, and adds maintenance and justification work. Not selected. |

Selecting option 1 does not erase the earlier experiments. It determines what
may justify a guarantee in the new formal contract. In particular, successful
retrieval of a declaration or an observed `:ok` return is not a substitute for
published documentation of the behavior being specified.

## What Conservative Treatment Means

Where documentation constrains behavior, formalize that constraint within its
stated context. Where it is silent or ambiguous, leave the guarantee weak or
the correspondence unresolved. Do not select a convenient successful behavior
and present it as the only possible outcome.

| Situation | Conservative treatment |
| --- | --- |
| A CLI option is documented, but its API-map equivalent is not | Keep the documented CLI behavior separate from the API correspondence. Do not claim equivalence without documentary support. |
| A return value or callback policy is only known from retrieved types or source | Retain it as earlier research evidence, outside the normative basis of this documentation-only contract. |
| The document does not settle malformed-input, file-access, or PLT failures | Do not assume normal completion, an empty result, or a particular error value. Preserve the lack of a documented guarantee. |
| Output syntax, completeness, or ordering is not specified for the chosen mode | Do not infer an exact grammar, complete coverage, or ordering from one sample or another mode's description. |
| The docs describe displayed specifications without a precise soundness theorem | Do not elevate them into a proved all-input behavioral contract for each analyzed function. State the limited documented meaning and remaining questions. |
| An input or API behavior falls outside the modeled scope | Make the scope limit visible. Do not report that case as successfully verified or as evidence that no issue exists. |

For example, the `--show-exported` ordering statement does not automatically
become an ordering guarantee for `--show`. Similarly, `--plt` selecting a PLT
does not establish that every named file exists, is readable, or can be loaded.

At the modeling level, unspecified behavior must not be excluded merely to
make a theorem pass. Preserve uncertainty in possible observations, and limit
claims accordingly. Failure or nonreturn cannot be ruled out where the sources
do not justify doing so. The precise Lean representation of this uncertainty
is still a design task; this note introduces no new runtime error tags or API.

Restricting a guarantee's scope can be appropriate, but the preconditions must
remain justified and useful. Do not make them false or unattainable simply to
obtain a vacuous proof. Concrete usage examples should expose both meaningful
covered cases and unresolved cases for developer validation.

## Proposed Formalization Work

The following is a documentation workflow, not an implemented Lean model:

1. Give each selected documentary statement an identifier and a source/version
   reference. Preserve its qualifications and interface context.
2. Record an interpretation and any ambiguity. Distinguish a modeling convention
   from a vendor guarantee; a data representation chosen for Lean adds no
   behavioral facts about the implementation.
3. Describe the relevant invocation, source/PLT context, and observable effects
   abstractly. Do not simulate an undocumented filesystem or operating system
   merely to obtain a total executable model.
4. Define only the relations or properties justified by those statements, leaving
   API-specific correspondence and other gaps explicit.
5. Review examples against the intended MissingSig usage, including cases for
   which the contract intentionally provides no sufficient guarantee.

An API connection that cannot be justified from the selected sources remains
an open boundary. A future conditional theorem may expose that boundary as
an explicit premise; such a theorem must not be reported as establishing the
premise or as certifying the external API. Additional assumptions require
separate review and must not be attributed to the public documentation.

The exact document subset, Lean data representations, and proof obligations
remain to be specified. No source-contract extraction algorithm, new inference
implementation, new runtime validation policy, or checked proof was produced
in this review.

## Consequences and Decision

The benefit is an auditable contract with a restrained claim boundary. The cost
is that some desired end-to-end guarantees may remain unavailable until the
documentation provides sufficient support or a later explicit decision changes
the evidence policy. No reduction in proof or maintenance effort is measured.

[Decision 0008](../decision/0008-formalize-public-documentation-conservatively.md)
records the selected policy. TypEr reuse and the certified MissingSig direction
from decision 0005 remain; the contract's assumptions and limitations are part
of that certification boundary. AGENTS.md, earlier records, application source,
and the expected RED test remain unchanged. This work reviewed documentation;
it did not rerun TypEr, Lynx, or the test suite and did not execute Lean.
