# Start with a Fixed Success Stub and Acceptance Tests

Date: 2026-12-26

Status: Accepted; the stub and five acceptance tests are implemented.

## Context

After reviewing the [candidate report](0002-expose-type-candidates-with-conditions-and-assumptions.md),
the developer requested automated tests expecting that result, then directed
that `infer/2` be implemented as the smallest successful stub.

## Decision

Keep the EndOfLifeDate prototype as a text fixture at
`test/fixtures/end_of_life_date/discovery_and_selection.ex.txt`. Preserve its
calling sequence and read it as the `source` argument. The `.ex.txt` extension
distinguishes input data from a compilation or test-loading target. Do not
provide implementations or mocks of the fixture's undefined functions.

Implement `infer/2` as a fixed-result development stub. It ignores the source
and options and returns `{:ok, report}` with the reviewed typespec strings,
membership condition, generalization assumption, and scope. Document that it
does not parse or analyze the source or validate options.

Use five acceptance tests to specify:

1. The discovery result candidate `{:ok, Enumerable.t()}`.
2. The combined operation's `binary()` input and `{:ok, term()}` result candidate.
3. The membership condition required for the illustrated normal continuation.
4. The explicit generalization from `"elixir"` to `binary()`.
5. The report's normal-completion scope.

Compare typespec source through parsed and normalized syntax so incidental
whitespace does not define the contract. The tests call `infer/2` and inspect
its report; they do not execute the fixture's scenario.

## Options and Consequences

| Option | Assessment |
| --- | --- |
| Leave `infer/2` undefined until inference is implemented | Preserves a failing test state, but prevents exercising a successful report exchange. Not selected for this stage. |
| Return the reviewed fixed report from a documented stub | Enables review of the call and report contract with minimal code. Can give misleading confidence if passing tests are described as evidence of inference. Selected with the limitation explicit. |

The observed introduction-stage `mix test` run completed with five passing
tests against the stub. This establishes agreement with the fixed report,
not parsing, type inference, source dependence, or soundness of the candidate
contracts. No Lean or Lynx proof is established by these tests.

Develop and review source-analysis behavior separately before claiming that
these report entries are derived from the caller.
