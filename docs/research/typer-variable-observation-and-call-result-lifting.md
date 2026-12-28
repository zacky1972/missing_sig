# Observing Variables and Lifting Call Results for TypEr

Date: 2026-12-28.

Status: Six local analysis probes completed. The transformations provide
evidence for a proposed MissingSig analysis path; automatic inference and
certification are not implemented.

## Question and Finding

Starting with the Discovery and Selection caller, how can Elixir code be
transformed so that TypEr exposes useful information about `product_ids`,
`product_id`, `data`, and the results required of the undefined functions?
The developer explicitly permits transformations of the analysis input.

**Expose variables as function results, and lift the results of undefined calls
into function parameters.** In the observed probes, this lets TypEr report both
the variable types and the `:ok`-pair requirements through an ordinary function
signature. It does not require implementations or mocks of the missing callees.

An additional transformation can express the previously proposed generalization
from the literal `"elixir"` to `binary()`. That transformation supplies an
explicit assumption; its result must not be described as a fact inferred from
the original caller alone. The `Enumerable.t()` label and the membership
condition also require source-level meaning to be retained alongside TypEr's
structural types.

This follows the [TypEr reuse decision](../decision/0005-reuse-typer-and-build-certified-missing-function-inference.md)
and builds on the [shared executable prototype](recursive-typer-prototype.md).
It proposes a processing approach, not a new architecture decision or an
implementation of `MissingSig.infer/2`.

## Original Input and Probe Scope

The unchanged original fixture is
`test/fixtures/end_of_life_date/discovery_and_selection.ex.txt`. Its relevant body is:

```elixir
{:ok, product_ids} = EndOfLifeDate.list_product_ids()
product_id = "elixir"
true = product_id in product_ids
{:ok, data} = EndOfLifeDate.fetch_and_parse(product_id)
{:ok, data}
```

The original variable name is `product_ids`. The source file's SHA-256 remains
`efeee7353d515bc9d4d14ccb22265b9d15ae371067b6b19bc1101954f4a0bd4e`.
The two missing functions were never supplied or executed. Only separate
analysis copies were compiled and passed to TypEr.

The probes used Elixir 1.21.0-rc.0, OTP 29.2.1, ERTS 17.1.4, and TypEr/Dialyzer
6.1 on Linux x86_64, with the same Elixir-aware PLT as the earlier research.
That PLT's preparation warnings remain documented in the earlier report.

The four observation-only controls were generated from the fixture's AST:
retain the original `run/0`, copy its body into an unannotated `observe/0`, and
append an observation expression. The two lifted examples were constructed
manually from the caller as small analysis copies. A general automatic
rewriting and result-mapping implementation has not been built.

## A. Expose Variables Through a Return Value

Add an unannotated observation function whose body follows the original
sequence and then returns the variables of interest:

```elixir
def observe() do
  {:ok, product_ids} = EndOfLifeDate.list_product_ids()
  product_id = "elixir"
  true = product_id in product_ids
  {:ok, data} = EndOfLifeDate.fetch_and_parse(product_id)
  {:ok, data}
  {product_ids, product_id, data}
end
```

No expected type is written onto `observe/0`. The existing `run/0` specification
remains attached only to `run/0`. TypEr printed:

```erlang
-spec observe() -> {_,<<_:48>>,_}.
```

The tuple positions identify the three variables. Individual-return controls
confirmed the same information:

| Observation expression appended to the body | Observed specification |
| --- | --- |
| `{product_ids, product_id, data}` | `observe() -> {_,<<_:48>>,_}` |
| `product_ids` | `observe() -> any()` |
| `product_id` | `observe() -> <<_:48>>` |
| `data` | `observe() -> any()` |

`<<_:48>>` denotes a bitstring of exactly 48 bits, hence a six-byte binary.
It does not encode the byte contents `"elixir"`; the literal remains separate
source evidence. `any()` is the top type, equivalent to `term()`. An anonymous
`_` in these printed specifications does not express a named relationship
between separate tuple fields.

All four controls still list the original undefined functions as unknown.
Observation alone exposes variable information, but does not make TypEr emit
contracts for those missing targets.

## B. Lift Undefined Call Results into Parameters

Replace each missing call expression with a fresh parameter representing the
value returned by that particular call occurrence. Keep the pattern matches
and subsequent uses:

```elixir
def observe(discovery_result, retrieval_result) do
  {:ok, product_ids} = discovery_result
  product_id = "elixir"
  true = product_id in product_ids
  {:ok, data} = retrieval_result
  {product_ids, product_id, data}
end
```

This was observed to produce:

```erlang
-spec observe({'ok',_},{'ok',_}) -> {_,<<_:48>>,_}.
```

Both lifted parameters represent **callee outputs**, not the original callees'
input parameters. In particular, `retrieval_result` is not the argument of
`fetch_and_parse/1`; the original argument is `product_id`.

| Original source occurrence | Analysis representation | Interpretation to retain |
| --- | --- | --- |
| Result of `EndOfLifeDate.list_product_ids()` | First parameter, `discovery_result` | Its `:ok`-pair shape is required for this caller's successful continuation. |
| Result of `EndOfLifeDate.fetch_and_parse(product_id)` | Second parameter, `retrieval_result` | Its `:ok`-pair shape is likewise required on this path. |
| Bound variables | Return positions 1, 2, and 3 | Map the reported types back to `product_ids`, `product_id`, and `data`. |
| Retrieval call's argument | Original binding of `product_id` | Retain its literal and any separately chosen generalization; it is not recovered from the second lifted parameter. |

The lifted code has no EndOfLifeDate calls. Accordingly, this run emitted no
unknown-function listing for those targets. This does not establish that the
missing functions exist. The analysis has instead made their unknown results
explicit inputs to a function TypEr can analyze.

These are requirements for normal completion of the analyzed path. They do not
exclude errors, exceptions, or nontermination from a future callee contract.
The two lifted values can range independently over values that the real calls
might never produce together. Dependencies on the original argument, external
state, side effects, and repeated calls need separate treatment.

## C. Express Binary Generalization Explicitly

To apply the previously proposed literal-to-binary generalization, replace
the literal binding with a parameter constrained by `is_binary/1`:

```elixir
def observe(product_id, discovery_result, retrieval_result)
    when is_binary(product_id) do
  {:ok, product_ids} = discovery_result
  true = product_id in product_ids
  {:ok, data} = retrieval_result
  {product_ids, product_id, data}
end
```

The observed result was:

```erlang
-spec observe(binary(),{'ok',_},{'ok',_}) -> {_,binary(),_}.
```

The guard is introduced by the generalization policy. TypEr is checking the
transformed problem, which already contains that premise. The result is not
independent evidence that the original callee accepts every binary, every
UTF-8 string, or every product ID. Keep the observed literal `"elixir"` and the
chosen abstraction `binary()` distinguishable in MissingSig's assumptions.

The membership condition is also widened by this transformation: it now concerns
the supplied `product_id`. When reporting the original example, retain the
original condition `"elixir" in product_ids` and identify which facts came from
the original source versus the generalized analysis.

## Interpreting the Desired Candidates

| Desired report information | Evidence available from these probes | Additional MissingSig responsibility |
| --- | --- | --- |
| Discovery's successful return candidate `{:ok, Enumerable.t()}` | Lifted first argument has an `:ok`-pair shape; payload remains unconstrained structurally. | Associate it with the correct original call and retain membership/enumeration meaning. |
| Retrieval's input candidate `binary()` | The literal is observed as a 48-bit binary; the generalized probe reports `binary()` with an explicit guard. | Map the original argument and record widening as an assumption. |
| Retrieval's successful return candidate `{:ok, term()}` | Lifted second argument has an `:ok`-pair shape; payload remains unconstrained. | Scope it to the caller's normal-completion requirements, without inventing an EOL schema. |
| `"elixir" in product_ids` | The operation is retained in the transformed body, but is not printed as a predicate in the signature. | Preserve the value-dependent condition separately. |

`Enumerable.t()` has the typespec definition `term()`. This was also confirmed
locally with `Code.Typespec.fetch_types(Enumerable)` on the probe toolchain.
Its intended protocol
meaning is useful documentation, but the alias alone does not enforce protocol
implementation. Neither changing `any()` to that label nor displaying the alias
constitutes an additional structural inference. The requirement that membership
works and yields `true` must remain visible separately. Nothing in these probes
establishes a string-only list, ordering, or a particular collection structure.

Thus the proposed pipeline is:

1. Identify original call occurrences and variable bindings, retaining provenance.
2. Generate observation functions and lifted call-result parameters.
3. Obtain function signatures from TypEr.
4. Map signature positions back to the original calls and variables.
5. Attach source-derived conditions and explicitly chosen generalizations.

Only the small transformed examples and TypEr interaction were exercised here.
Steps for general automatic rewriting, mapping, and report construction remain
implementation work; the fixed MissingSig report has not changed.

## Critical Comparison

| Method | Benefit | Limitation or cost |
| --- | --- | --- |
| Return observation only | Small transformation; exposes bound values using TypEr's normal output. Individual controls help confirm tuple-position interpretation. | Missing calls remain unknown; the result does not identify their required return shapes as separate contracts. |
| Lift call results and return observations | Exposes successful-result requirements and variable information in one signature without implementing the missing functions. | Requires accurate call-occurrence mapping and a stated abstraction of effects and dependencies. It does not infer every callee behavior. |
| Add explicit binary generalization | Produces the chosen broader candidate while preserving the guard as a visible premise. | Risks circular claims if the introduced assumption is presented as inferred knowledge or product-ID validation. |
| Extract variable environments from deeper Dialyzer internals | Could expose more facts at selected program points without observation functions. | No working extraction path was demonstrated in this investigation. Internal interfaces and source-position mapping require additional research; the inspected exported dataflow entrypoint returns function types rather than a ready-to-use source-variable report. |
| Insert the desired output specifications directly | Can influence or constrain the analyzer's output. | Does not provide independent evidence that those specifications were derived from the caller. Not used to establish the results above. |

Lifting plus observation is the most directly useful demonstrated approach for
this example. It supports the decision to reuse TypEr while MissingSig supplies
the missing source-to-analysis and analysis-to-report processing. This is a
research recommendation, not a completed soundness argument or measured
reduction in implementation effort.

For a certified implementation, specify and justify the correspondence between
each original call occurrence and lifted parameter, between selected variable
bindings and returned observations, and between the reported candidate and its
normal-completion scope. Generalization rules need explicit assumptions and
guarantees. Branches, rebinding, nested scopes, exceptions, macros, dynamic calls,
and effects require defined support boundaries rather than extrapolation from
this straight-line example. The TypEr trust boundary from decision 0005 remains.

## Reproduction with the Shared Prototype

The accompanying `typer-variable-observation-and-call-result-lifting/` directory
contains the six actual Elixir input snapshots and `observed-results.json`.
The `all`, `product_ids`, `product_id`, and `data` snapshots contain the original
body plus their observation function; `lifted` and `generalized` contain the
corresponding analysis copies shown above. They are research inputs outside
the application's compilation paths, not new library API implementations.

With the documented toolchain and the earlier Elixir-aware PLT available, set
`TYPER_PLT` to its path and run from the repository root on `dev`:

```sh
elixir -r docs/research/prototypes/typer_probe.ex -e '
directory = "docs/research/typer-variable-observation-and-call-result-lifting"
for name <- ["all", "product_ids", "product_id", "data", "lifted", "generalized"] do
  IO.puts("=== #{name} ===")
  result = MissingSig.Prototypes.TypErProbe.run(
    Path.join(directory, "#{name}.ex"),
    System.fetch_env!("TYPER_PLT"),
    Path.join("_build/typer_variable_observation", name)
  )
  IO.inspect(result, label: "TypEr return")
end
'
```

The recorded invocations used scratch copies with identical contents; their
paths are normalized to `<probe>` below. All six analyses completed with process
status 0 and API return `:ok`. No analysis function or missing callee was run.
Compilation itself can execute module-body code and macros; these reviewed
input snapshots are not a general untrusted-source parsing facility.

The documented loop was subsequently run against all six retained input files.
It completed with status 0 and reproduced each `observe` signature below. That
recheck and the local Enumerable type lookup are also retained in the JSON
evidence; this did not execute the observation functions or change MissingSig.

## Full Captured Outputs

The outputs are reproduced in this page so they are visible in generated ExDoc.
Only per-case section separators and scratch paths are normalized. The JSON
records retain input hashes, environment information, statuses, and outputs.

| Input snapshot | Captured output |
| --- | --- |
| `all.ex` | [Tuple observation](#tuple-observation-output) |
| `product_ids.ex` | [product_ids observation](#product-ids-observation-output) |
| `product_id.ex` | [product_id observation](#product-id-observation-output) |
| `data.ex` | [data observation](#data-observation-output) |
| `lifted.ex` | [Lifted call results](#lifted-call-results-output) |
| `generalized.ex` | [Explicit binary generalization](#binary-generalization-output) |

### Tuple Observation Output

Input: `docs/research/typer-variable-observation-and-call-result-lifting/all.ex`. Process exit status: `0`.

```text
    warning: EndOfLifeDate.list_product_ids/0 is undefined (module EndOfLifeDate is not available or is yet to be defined). Make sure the module name is correct and has been specified in full (or that an alias has been defined)
    │
  6 │     {:ok, product_ids} = EndOfLifeDate.list_product_ids()
    │                                        ~
    │
    └─ <probe>/all.ex:6:40: :"Elixir.MissingSig.VariableObservation.all".run/0
    └─ <probe>/all.ex:14:40: :"Elixir.MissingSig.VariableObservation.all".observe/0

    warning: EndOfLifeDate.fetch_and_parse/1 is undefined (module EndOfLifeDate is not available or is yet to be defined). Make sure the module name is correct and has been specified in full (or that an alias has been defined)
    │
  9 │     {:ok, data} = EndOfLifeDate.fetch_and_parse(product_id)
    │                                 ~
    │
    └─ <probe>/all.ex:9:33: :"Elixir.MissingSig.VariableObservation.all".run/0
    └─ <probe>/all.ex:17:33: :"Elixir.MissingSig.VariableObservation.all".observe/0

 Unknown functions: [{'Elixir.EndOfLifeDate',fetch_and_parse,1},
                     {'Elixir.EndOfLifeDate',list_product_ids,0}]

%% File: "<probe>/all_erl/Elixir.MissingSig.VariableObservation.all.erl"
%% ------------------------------------------------------------------------------------------------------------------------------
-spec '__info__'('attributes' | 'compile' | 'functions' | 'macros' | 'md5' | 'exports_md5' | 'module' | 'deprecated' | 'struct') -> any().
-spec observe() -> {_,<<_:48>>,_}.
-spec run() -> {'ok',term()}.
-spec module_info() -> [{'attributes' | 'compile' | 'exports' | 'md5' | 'module' | 'native',_}].
-spec module_info('attributes' | 'compile' | 'exports' | 'functions' | 'md5' | 'module' | 'native' | 'native_addresses' | 'nifs') -> any().
TypEr return: :ok
```

### Product IDs Observation Output

Input: `docs/research/typer-variable-observation-and-call-result-lifting/product_ids.ex`. Process exit status: `0`.

```text
    warning: EndOfLifeDate.list_product_ids/0 is undefined (module EndOfLifeDate is not available or is yet to be defined). Make sure the module name is correct and has been specified in full (or that an alias has been defined)
    │
  6 │     {:ok, product_ids} = EndOfLifeDate.list_product_ids()
    │                                        ~
    │
    └─ <probe>/product_ids.ex:6:40: :"Elixir.MissingSig.VariableObservation.product_ids".run/0
    └─ <probe>/product_ids.ex:14:40: :"Elixir.MissingSig.VariableObservation.product_ids".observe/0

    warning: EndOfLifeDate.fetch_and_parse/1 is undefined (module EndOfLifeDate is not available or is yet to be defined). Make sure the module name is correct and has been specified in full (or that an alias has been defined)
    │
  9 │     {:ok, data} = EndOfLifeDate.fetch_and_parse(product_id)
    │                                 ~
    │
    └─ <probe>/product_ids.ex:9:33: :"Elixir.MissingSig.VariableObservation.product_ids".run/0
    └─ <probe>/product_ids.ex:17:33: :"Elixir.MissingSig.VariableObservation.product_ids".observe/0

 Unknown functions: [{'Elixir.EndOfLifeDate',fetch_and_parse,1},
                     {'Elixir.EndOfLifeDate',list_product_ids,0}]

%% File: "<probe>/product_ids_erl/Elixir.MissingSig.VariableObservation.product_ids.erl"
%% ----------------------------------------------------------------------------------------------------------------------------------------------
-spec '__info__'('attributes' | 'compile' | 'functions' | 'macros' | 'md5' | 'exports_md5' | 'module' | 'deprecated' | 'struct') -> any().
-spec observe() -> any().
-spec run() -> {'ok',term()}.
-spec module_info() -> [{'attributes' | 'compile' | 'exports' | 'md5' | 'module' | 'native',_}].
-spec module_info('attributes' | 'compile' | 'exports' | 'functions' | 'md5' | 'module' | 'native' | 'native_addresses' | 'nifs') -> any().
TypEr return: :ok
```

### Product ID Observation Output

Input: `docs/research/typer-variable-observation-and-call-result-lifting/product_id.ex`. Process exit status: `0`.

```text
    warning: EndOfLifeDate.list_product_ids/0 is undefined (module EndOfLifeDate is not available or is yet to be defined). Make sure the module name is correct and has been specified in full (or that an alias has been defined)
    │
  6 │     {:ok, product_ids} = EndOfLifeDate.list_product_ids()
    │                                        ~
    │
    └─ <probe>/product_id.ex:6:40: :"Elixir.MissingSig.VariableObservation.product_id".run/0
    └─ <probe>/product_id.ex:14:40: :"Elixir.MissingSig.VariableObservation.product_id".observe/0

    warning: EndOfLifeDate.fetch_and_parse/1 is undefined (module EndOfLifeDate is not available or is yet to be defined). Make sure the module name is correct and has been specified in full (or that an alias has been defined)
    │
  9 │     {:ok, data} = EndOfLifeDate.fetch_and_parse(product_id)
    │                                 ~
    │
    └─ <probe>/product_id.ex:9:33: :"Elixir.MissingSig.VariableObservation.product_id".run/0
    └─ <probe>/product_id.ex:17:33: :"Elixir.MissingSig.VariableObservation.product_id".observe/0

 Unknown functions: [{'Elixir.EndOfLifeDate',fetch_and_parse,1},
                     {'Elixir.EndOfLifeDate',list_product_ids,0}]

%% File: "<probe>/product_id_erl/Elixir.MissingSig.VariableObservation.product_id.erl"
%% --------------------------------------------------------------------------------------------------------------------------------------------
-spec '__info__'('attributes' | 'compile' | 'functions' | 'macros' | 'md5' | 'exports_md5' | 'module' | 'deprecated' | 'struct') -> any().
-spec observe() -> <<_:48>>.
-spec run() -> {'ok',term()}.
-spec module_info() -> [{'attributes' | 'compile' | 'exports' | 'md5' | 'module' | 'native',_}].
-spec module_info('attributes' | 'compile' | 'exports' | 'functions' | 'md5' | 'module' | 'native' | 'native_addresses' | 'nifs') -> any().
TypEr return: :ok
```

### Data Observation Output

Input: `docs/research/typer-variable-observation-and-call-result-lifting/data.ex`. Process exit status: `0`.

```text
    warning: EndOfLifeDate.list_product_ids/0 is undefined (module EndOfLifeDate is not available or is yet to be defined). Make sure the module name is correct and has been specified in full (or that an alias has been defined)
    │
  6 │     {:ok, product_ids} = EndOfLifeDate.list_product_ids()
    │                                        ~
    │
    └─ <probe>/data.ex:6:40: :"Elixir.MissingSig.VariableObservation.data".run/0
    └─ <probe>/data.ex:14:40: :"Elixir.MissingSig.VariableObservation.data".observe/0

    warning: EndOfLifeDate.fetch_and_parse/1 is undefined (module EndOfLifeDate is not available or is yet to be defined). Make sure the module name is correct and has been specified in full (or that an alias has been defined)
    │
  9 │     {:ok, data} = EndOfLifeDate.fetch_and_parse(product_id)
    │                                 ~
    │
    └─ <probe>/data.ex:9:33: :"Elixir.MissingSig.VariableObservation.data".run/0
    └─ <probe>/data.ex:17:33: :"Elixir.MissingSig.VariableObservation.data".observe/0

 Unknown functions: [{'Elixir.EndOfLifeDate',fetch_and_parse,1},
                     {'Elixir.EndOfLifeDate',list_product_ids,0}]

%% File: "<probe>/data_erl/Elixir.MissingSig.VariableObservation.data.erl"
%% --------------------------------------------------------------------------------------------------------------------------------
-spec '__info__'('attributes' | 'compile' | 'functions' | 'macros' | 'md5' | 'exports_md5' | 'module' | 'deprecated' | 'struct') -> any().
-spec observe() -> any().
-spec run() -> {'ok',term()}.
-spec module_info() -> [{'attributes' | 'compile' | 'exports' | 'md5' | 'module' | 'native',_}].
-spec module_info('attributes' | 'compile' | 'exports' | 'functions' | 'md5' | 'module' | 'native' | 'native_addresses' | 'nifs') -> any().
TypEr return: :ok
```

### Lifted Call Results Output

Input: `docs/research/typer-variable-observation-and-call-result-lifting/lifted.ex`. Process exit status: `0`.

```text
%% File: "<probe>/lifted_erl/Elixir.MissingSig.VariableObservation.Lifted.erl"
%% ------------------------------------------------------------------------------------------------------------------------------------
-spec '__info__'('attributes' | 'compile' | 'functions' | 'macros' | 'md5' | 'exports_md5' | 'module' | 'deprecated' | 'struct') -> any().
-spec observe({'ok',_},{'ok',_}) -> {_,<<_:48>>,_}.
-spec module_info() -> [{'attributes' | 'compile' | 'exports' | 'md5' | 'module' | 'native',_}].
-spec module_info('attributes' | 'compile' | 'exports' | 'functions' | 'md5' | 'module' | 'native' | 'native_addresses' | 'nifs') -> any().
TypEr return: :ok
```

### Binary Generalization Output

Input: `docs/research/typer-variable-observation-and-call-result-lifting/generalized.ex`. Process exit status: `0`.

```text
%% File: "<probe>/generalized_erl/Elixir.MissingSig.VariableObservation.Generalized.erl"
%% ----------------------------------------------------------------------------------------------------------------------------------------------
-spec '__info__'('attributes' | 'compile' | 'functions' | 'macros' | 'md5' | 'exports_md5' | 'module' | 'deprecated' | 'struct') -> any().
-spec observe(binary(),{'ok',_},{'ok',_}) -> {_,binary(),_}.
-spec module_info() -> [{'attributes' | 'compile' | 'exports' | 'md5' | 'module' | 'native',_}].
-spec module_info('attributes' | 'compile' | 'exports' | 'functions' | 'md5' | 'module' | 'native' | 'native_addresses' | 'nifs') -> any().
TypEr return: :ok
```


## Primary References

- [TypEr command reference](https://www.erlang.org/doc/apps/dialyzer/typer_cmd.html): function-specification output and PLT selection.
- [Erlang type notation](https://www.erlang.org/docs/28/system/typespec.html): bitstring types, top types, and function specifications.
- [Enumerable type documentation](https://elixir.hexdocs.pm/Enumerable.html#t:t/0): `t()` is defined as `term()`. The displayed web documentation was Elixir 1.20.5; the executable probes used 1.21.0-rc.0.
- [OTP source for dataflow analysis](https://github.com/erlang/otp/blob/6c3c93a67d57d665c2fe204fcf587cb22eaf328f/lib/dialyzer/src/dialyzer_dataflow.erl): the inspected `get_fun_types/5` interface.

The web references were consulted on 2026-12-28. The recorded local toolchain
versions and observed outputs define the scope of the executable evidence.
