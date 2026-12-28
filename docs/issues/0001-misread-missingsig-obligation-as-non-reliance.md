# Misreading MissingSig's Obligation as Non-Reliance on TypEr Results

Date: 2026-12-28.

Status: Misunderstanding recorded. Decision wording is corrected by
[decision 0010](../decision/0010-missingsig-must-not-require-unspecified-or-undefined-typer-behavior.md).
Implementation conformance has not been established.

## Developer's Instruction

Record the requirement that MissingSig must not require unspecified behavior
or undefined behavior from TypEr, and that MissingSig must strictly uphold
this specification.

The subject of the obligation is MissingSig. It is a requirement on what
MissingSig may require of the external TypEr component.

## Assistant's Misinterpretation

The assistant first restated the instruction as avoiding reliance on particular
results when documentation provides no guarantee. After the developer rejected
that interpretation, the assistant proposed restricting generated code, inputs,
and usage conditions so that problematic invocations would not arise.

Those restatements replaced the requested MissingSig specification obligation
with a weaker non-reliance policy or a particular possible enforcement approach.
The developer clarified that MissingSig must uphold the specification that it
does not require these behaviors from TypEr.

## Cause and Impact

The observable error was a change in the meaning and level of the requirement:
from an obligation imposed on MissingSig to a statement about interpreting
TypEr results, followed by a proposed input-restriction mechanism.

This could have produced a decision that merely limited claims about TypEr
while failing to require MissingSig's own conformance. It also risked selecting
an enforcement mechanism before that mechanism had been specified or reviewed.

No decision 0010 had been written before the clarification. The mistaken
interpretations occurred in the conversation; no runtime implementation was
changed to enforce them.

## Correction

Record the explicit normative requirement in decision 0010 and clarify its
relationship to the conservative policy in
[decision 0008](../decision/0008-formalize-public-documentation-conservatively.md).
Keep enforcement design and evidence of conformance separate from recording
the requirement. This issue preserves the misunderstanding and the correction;
it does not claim that an implementation or proof already enforces the policy.
