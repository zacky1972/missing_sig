# Reuse TypEr and Build Certified Missing-Function Inference

Date: 2026-12-28.

Status: Accepted architectural direction; integration, formal specifications,
and certified implementation are pending.

## Context

The [TypEr investigation](../research/typer-undefined-function-inference.md)
found that the tested stock TypEr configurations reported the Discovery and
Selection prototype's undefined callees as unknown and produced specifications
for the implemented caller instead. They did not produce the requested
input/output candidates for the undefined functions.

The [tooling survey](../research/existing-elixir-type-inference-tools.md)
identified existing integration and translation approaches. These can inform
reuse, but no surveyed wrapper was demonstrated to supply MissingSig's complete
report unchanged. Following review, the developer selected TypEr reuse with
MissingSig concentrating on the missing capabilities and a certified
implementation.

## Decision

Reuse TypEr as part of MissingSig's analysis architecture. Use an existing
wrapper when it fits the required integration; otherwise integrate with TypEr
through an appropriate interface. The particular wrapper, interface, and
supported toolchain versions remain to be evaluated and selected.

Concentrate MissingSig's implementation on capabilities that TypEr does not
provide for the intended use: deriving candidate input and output types of
undefined functions from caller code, tracing arguments and returned values,
propagating pattern and subsequent-use constraints, and retaining conditions,
assumptions, and the scope of the candidates. The undefined functions must not
need implementations or mocks. Reuse suitable existing functionality rather
than independently rebuilding capabilities already supplied by TypEr or an
appropriate integration component.

Develop MissingSig as a **certified processing system**. Formalize the supported
caller semantics, constraint derivation, and candidate interpretation, and
establish machine-checked correctness guarantees for the implemented processing
within an explicit scope. Certification must relate the reported candidates
to their specified meaning and assumptions; it must not turn a caller's
normal-completion requirements into an unsupported claim about every behavior
of an undefined function.

Make the boundary between reused analysis and certified MissingSig processing
explicit. Record which facts come from TypEr, which transformations and
derivations are checked, and which components or imported facts are trusted.
Reusing TypEr does not by itself certify TypEr, its wrapper, source translation,
or the entire pipeline. How imported results are justified or checked, the
trusted computing base, proof obligations, and proof tools remain design
questions to resolve before claiming the corresponding guarantees.

Follow AGENTS.md when refining this architecture: compare integration and
certification choices, specify their contracts, and validate concrete usage
examples and expected results before implementing them. Keep proven properties,
assumptions, unsupported cases, and pending work visible in the public record.

## Options and Consequences

| Option | Assessment |
| --- | --- |
| Use stock TypEr or a wrapper as the whole solution | Reuses existing analysis, but the observed behavior lacks the undefined-callee candidates and associated conditions. Insufficient for the intended purpose. |
| Independently rebuild the whole analysis stack | Allows a unified design, but duplicates existing functionality and expands implementation, proof, and maintenance scope. Not selected as the architectural basis. |
| Reuse TypEr, through a suitable wrapper where applicable, and certify MissingSig's complementary processing | Selected. Focuses new work on the missing capability while making the correctness boundary reviewable. Requires integration contracts, explicit trust assumptions, and checked proofs for the stated guarantees. |

The intended gain is focused implementation and certification effort. No
reduction in development cost or proof effort has been measured. Version
coordination, source adaptation, and imported-analysis assumptions remain
costs to assess through concrete examples.

This decision establishes the direction. It does not select a wrapper or proof
architecture, install a dependency, change the existing candidate-report
contract, or establish a completed proof. The fixed development stub remains
the current implementation; its passing tests are not evidence of inference
or certification. Earlier research and decision records are preserved.
