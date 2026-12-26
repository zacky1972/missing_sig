# Expose Type Candidates with Conditions and Assumptions

Date: 2026-12-26

Status: Accepted initial interface direction; inference remains unimplemented.

## Context

The EndOfLifeDate Discovery and Selection prototype calls the undefined
functions `list_product_ids/0` and `fetch_and_parse/1`. A report containing only
literal and unresolved-variable markers did not meet the developer's intended
result: concrete candidate function types should be produced.

## Decision

Use the proposed call `MissingSig.infer(source, entrypoint: entrypoint)`, where
`source` is an Elixir source-code string and `entrypoint` identifies a module,
function, and arity. The intended analysis does not require executing the caller
or supplying the undefined callees.

For the initial successful-result contract, return `{:ok, report}`. The report
contains:

- `specs`: a map from function identifiers to readable Elixir typespec strings.
- `conditions`: a map from function identifiers to required predicate strings.
- `assumptions`: a map recording observed arguments and their generalization.
- `scope`: `:normal_completion_requirements` for this first example.

The reviewed candidate types for the prototype are:

```elixir
@spec list_product_ids() :: {:ok, Enumerable.t()}
@spec fetch_and_parse(binary()) :: {:ok, term()}
```

Retain the condition `"elixir" in product_ids` and the assumption that the
observed literal `"elixir"` is generalized to `binary()`. The example does not
establish a string-only list, acceptance of every binary, a payload schema,
or the complete error behavior of the future functions. The broad payload
type records the absence of further structural requirements in this caller.

## Options and Consequences

| Option | Assessment |
| --- | --- |
| Return only extracted symbolic constraints | Can support an internal analysis stage, but leaves the requested candidate function types unresolved. Insufficient as the user-facing result. |
| Return typespec strings alone | Gives a concrete interface view, but loses value-dependent conditions and generalization assumptions. Not selected alone. |
| Return candidate types together with conditions, assumptions, and scope | Makes the expected result and its limits reviewable. Adds report fields that must stay consistent. Selected. |

`Enumerable.t()` is a documentary protocol type whose typespec definition is
`term()`; its name alone does not enforce enumerability. The required operation
and membership condition therefore remain relevant beyond the typespec string.
See the [official Enumerable documentation](https://elixir.hexdocs.pm/Enumerable.html#t:t/0).

Supported syntax, source analysis, inference rules, failure diagnostics, and
proof obligations remain to be specified and implemented. This report does
not establish the actual behavior of an unimplemented function.
