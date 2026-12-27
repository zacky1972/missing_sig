# TypEr and Candidate Types for Undefined Functions

Date: 2026-12-28.

Status: Research with observed local probes. No inference implementation or
backend has been selected. MissingSig still returns its fixed development report.

## Question and Finding

Can TypEr derive candidate input and output types for the undefined functions
in the Discovery and Selection example, without supplying implementations or
mocks of those functions?

**In the tested configurations, stock TypEr did not emit specifications for
the two undefined functions.** It listed them as unknown and emitted a type for
the implemented caller instead. Supplying Elixir library information, removing
the caller's existing specification, and calling the exported Erlang API did
not change that distinction. This is a bounded observation, not a proof that
every transformation or extension of the underlying analysis is impossible.

The [companion library survey](existing-elixir-type-inference-tools.md) examines
existing integrations and which work MissingSig could reuse.

## Input and Intended Evidence

The input is the existing fixture
`test/fixtures/end_of_life_date/discovery_and_selection.ex.txt` at MissingSig
revision `56be0372e1db431a1acffef82067dfcbc273afd4ac7ebf53423850280e8eb94d`.
Its file-content SHA-256 is
`efeee7353d515bc9d4d14ccb22265b9d15ae371067b6b19bc1101954f4a0bd4e`.
The entrypoint is `EndOfLifeDate.Proposals.DiscoveryAndSelection.run/0`:

```elixir
{:ok, product_ids} = EndOfLifeDate.list_product_ids()
product_id = "elixir"
true = product_id in product_ids
{:ok, data} = EndOfLifeDate.fetch_and_parse(product_id)
{:ok, data}
```

The two remote functions remain undefined throughout these probes. The caller
is compiled for debug information but never invoked. Neither EOL retrieval nor
network behavior is exercised. The fixture and application source are preserved.

The existing [candidate-report decision](../decision/0002-expose-type-candidates-with-conditions-and-assumptions.md)
expects the following **proposals about normal completion**, rather than a
complete specification of every possible callee outcome:

```elixir
@spec list_product_ids() :: {:ok, Enumerable.t()}
@spec fetch_and_parse(binary()) :: {:ok, term()}
```

The associated membership condition and input-generalization assumption matter:

| Observation in the caller | Candidate information | Limit |
| --- | --- | --- |
| `{:ok, product_ids} = ...` | Discovery must supply an `:ok` pair on the selected successful path. | It does not establish that discovery can never return an error or raise. |
| `true = product_id in product_ids` | Membership must complete and find `"elixir"` on that path; the collection must support the operation. | It does not require a list, all-string elements, ordering, or successful termination for every collection. |
| The actual retrieval argument is `"elixir"`. | Record that observed binary literal. | Generalizing it to `binary()` is a stated design assumption, not evidence that every binary is an accepted product ID. |
| `{:ok, data} = ...`, with no inspection of `data` | An `:ok` pair with otherwise unconstrained payload is sufficient for the remaining code. | No lifecycle-data schema can be recovered from these uses. |

`Enumerable.t()` is a documentary protocol type, not a structural restriction
that enforces protocol implementation: its underlying definition is `term()`.
Keep the operational membership requirement separately. The fixture's `in`
expression is retained; this research does not choose the EOL library's final
collection representation or error policy.

## Probe Environment and Controls

The local environment used Linux x86_64, Erlang/OTP 29.2.1, ERTS 17.1.4,
Dialyzer/TypEr 6.1, and Elixir 1.21.0-rc.0 compiled for OTP 29. These are the
versions actually exercised, not a statement about the developer's machine.
The version-specific OTP source was inspected at commit
`6c3c93a67d57d665c2fe204fcf587cb22eaf328f`.

Two PLTs were constructed outside application source:

| PLT | Included applications | Observed preparation result |
| --- | --- | --- |
| Base | `erts kernel stdlib` | File produced; exit status 2, with unknown compiler/crypto functions and types. |
| Elixir-aware | Base plus `compiler crypto parsetools elixir` | File produced; exit status 2, with unknown `{IEx.Server, :run_from_shell, 2}` and `{Logger, :flush, 0}`. |

These preparation runs emitted warnings and are not reported as clean checks.
An initial attempt to locate the Elixir application using `dialyzer -pa`
failed with status 1. Setting `ERL_LIBS` to the Elixir installation's `lib`
directory supplied application discovery for the subsequent comparison.

Inspection of the resulting classic PLT confirmed entries for `{Enum, :__in__, 2}`
and `{Enum, :member?, 2}`, and no entries for either missing EndOfLifeDate function.
Thus the Elixir-aware comparison supplies standard-library information without
silently supplying the proposed domain API.

An unrelated implemented Erlang module is the positive control. It has
`increment/1`, guarded by `is_integer/1`, and `tag/1`, returning `{ok, X}`.
It is not a replacement for either missing function.

## Observed Results

| Probe | Exit status | Observation |
| --- | --- | --- |
| Positive control, base PLT | 0 | Emits `increment(integer()) -> integer()` and `tag(_) -> {'ok',_}`. |
| Original Elixir source passed directly to the TypEr CLI | 1 | Reports `no file(s) to analyze`; no source analysis is established. |
| Manually transcribed Erlang caller using `Enum.member?/2`, base PLT | 0 | Lists the two domain functions and `Enum.member?/2` as unknown; emits only `run() -> {'ok',_}`. |
| Same transcription, Elixir-aware PLT | 0 | Only the two domain functions remain unknown; still no specifications for them. |
| List-only control using `lists:member/2`, base PLT | 0 | Both domain functions remain unknown; emits only the caller's `run/0` specification. This control narrows the collection semantics and is not an equivalent replacement for the original example. |
| Actual Elixir debug forms converted to Erlang source, existing wrapper spec retained, Elixir-aware PLT | 0 | Lists the two domain functions as unknown; prints `run() -> {'ok',term()}` and generated support-function specs. |
| Same debug forms with all `spec` attributes removed, Elixir-aware PLT | 0 | Lists the same two unknown functions; prints `run() -> {'ok',_}` and generated support-function specs. |
| Compiled Elixir BEAM passed directly to the TypEr CLI | 1 | Reports `no file(s) to analyze`. Dialyzer's BEAM support must not be assumed to be TypEr CLI support. |
| `:typer_core.run/1` on the converted source with `no_spec: true` | 0 | Prints the same unknown functions and caller typing, then returns `:ok`; no structured candidate map for the missing callees is returned. |

The actual compiler expansion in this Elixir version uses
`Enum.__in__(product_id, product_ids)`. The manual `Enum.member?/2` transcription
is a separate simplified control; the debug-form probe avoids relying on that
manual translation. Removing specifications avoids treating the pre-existing
`@spec run() :: {:ok, term()}` as newly inferred evidence.

The central output without the wrapper specification was:

```erlang
Unknown functions: [{'Elixir.EndOfLifeDate',fetch_and_parse,1},
                    {'Elixir.EndOfLifeDate',list_product_ids,0}]
-spec run() -> {'ok',_}.
```

This excerpt omits generated support-function specifications. A zero process
exit status here means the TypEr operation completed; it does not mean that the
undefined callees were inferred or that the scenario can execute successfully.

## Why These Results Fit the Inspected Implementation

TypEr presents type information for functions in the supplied Erlang modules.
In the inspected `typer_core` source, `get_type_info/1` calls
`remove_external/3` before success-typing analysis. Unknown external targets
are reported after checking PLT and built-in knowledge. The remaining call
graph is passed to `dialyzer_succ_typings:analyze_callgraph/5`, and output is
generated for functions collected from the analyzed files.

The unknown-function listing is therefore a useful list of unresolved targets,
but is not a reverse-inference report for those targets. The caller's successful
return shape does not automatically become a specification for each missing
callee. This interpretation concerns the inspected path and observed outputs;
it does not claim that no internal constraints ever concern these expressions.

The exported `typer_core:run/1` entrypoint, added in OTP 25, permits integration
and configurable output callbacks. In the inspected version its module is
marked `moduledoc false`, and it returns `ok`, not an inference-result structure.
Capturing its messages can improve integration but cannot manufacture missing
candidate information. Deeper Dialyzer modules require separate compatibility
assessment; for example, this OTP version loads classic PLTs through
`dialyzer_cplt:from_file/1`, while `dialyzer_plt:from_file/1` is unavailable.

## MissingSig Work Still Needed

The current `infer/2` ignores both arguments and returns a fixed map. Its
passing acceptance tests do not establish any of the capabilities below.

| Capability | TypEr contribution observed or available | MissingSig-specific work |
| --- | --- | --- |
| Elixir source and entrypoint handling | CLI accepts Erlang source; the probe required a debug-form bridge. | Parse source, resolve aliases/imports and the selected entrypoint, and define the supported expansion boundary without requiring missing callee bodies. Report unsupported constructs. |
| Unknown-function identification | Lists unresolved remote MFAs. | Distinguish intended missing targets from absent dependencies and unresolved dynamic calls; retain call sites and source locations. |
| Argument candidates | No missing-callee input specification was printed. | Follow bindings such as `product_id = "elixir"`; aggregate observed arguments and retain the difference between a literal and a generalized accepted domain. |
| Return requirements | Caller return typing is available. | Propagate pattern and subsequent-use requirements back to each unknown result, preserving tuple shape and unconstrained fields. |
| Path and value constraints | No membership condition was printed as a callee contract. | Retain `"elixir" in product_ids` and the successful-path scope, rather than claiming every result satisfies it. |
| Combining evidence | Success typing analyzes implemented code. | Specify how multiple calls, branches, conflicting requirements, and correlations affect candidates; expose inconsistency or insufficiency instead of inventing a signature. |
| Elixir report | Erlang specifications are printed for existing functions. | Produce the agreed `specs`, `conditions`, `assumptions`, scope, and evidence provenance; translation alone is insufficient. |

For this example, a small investigation could start with literal binding,
`:ok`-pair patterns, and the membership predicate. That describes a possible
next scope, not completed inference or approval to implement it. Future checks
should change the argument literal, tuple tag, and downstream use and confirm
that reports change accordingly. Such checks would distinguish analysis from
the current constant report. Unsupported cases and contradictory paths also
need visible outcomes. No new acceptance policy is decided here.

## Critical Comparison of Integration Options

| Option | Benefit for the intended caller | Limitation and maintenance cost |
| --- | --- | --- |
| Wrap the stock TypEr CLI | Reuses an existing executable and supplies useful existing-function typings. | Requires an Elixir bridge and PLT management; tested output lacks the requested missing-callee candidates. A CLI wrapper alone does not meet the purpose. |
| Call exported `typer_core:run/1` | Avoids shell-output plumbing and allows callback integration. | Same analysis behavior in the probe; no structured missing-callee result. Still requires source adaptation and version checks. |
| Build a focused caller-constraint layer, optionally consulting existing typings | Directly addresses undefined functions, source evidence, and normal-completion requirements. Known-function typings could inform downstream constraints. | Requires specified propagation and generalization rules, unsupported-case reporting, and validation. It must not advertise complete implementation contracts from one caller. |
| Instrument or extend deeper TypEr/Dialyzer internals | Might expose reusable intermediate facts and reduce some duplicated analysis. | No working extraction path was demonstrated here. Internal API changes, solver assumptions, and mapping back to Elixir source introduce investigation and maintenance work. |

The research favors investigating the focused constraint layer as the missing
capability, while reusing existing tooling where it provides relevant facts.
This is not a backend selection or a measured efficiency claim. Do not add
invented callee implementations, suppress unknown-function evidence, or treat
the caller's `run/0` typing as completion of MissingSig's purpose.

## Reproduction and Retained Evidence

The accompanying `typer-undefined-function-inference/` directory contains a
research-only bridge script, three small Erlang controls, normalized observed
outputs, and the library-survey snapshot. It contains no PLTs, BEAM files,
installed toolchains, or replacement domain implementations. Output paths in
the evidence JSON use `<probe>` in place of the local scratch directory.

With the stated tools on `PATH`, run from the MissingSig repository root:

```sh
probe=_build/typer_research
mkdir -p "$probe"
elixir docs/research/typer-undefined-function-inference/prepare.exs \
  test/fixtures/end_of_life_date/discovery_and_selection.ex.txt "$probe"
dialyzer --build_plt --apps erts kernel stdlib --output_plt "$probe/base.plt"
```

The reported base build produced a PLT despite status 2; inspect its diagnostics
before continuing. Set `ERL_LIBS` to the actual Elixir installation's `lib`
directory (not a project directory), then add library information:

```sh
dialyzer --add_to_plt --plt "$probe/base.plt" \
  --output_plt "$probe/elixir.plt" --apps compiler crypto parsetools elixir
typer --show --plt "$probe/base.plt" \
  docs/research/typer-undefined-function-inference/positive_control.erl
typer --show --plt "$probe/elixir.plt" "$probe/bridge_without_specs.erl"
```

The reported Elixir-aware build also had status 2, for the limited missing
applications listed above. These commands reproduce an investigation, not a
new project quality gate. Inspect actual versions, warnings, and PLT contents;
do not assume the same result on a different toolchain.

For the API comparison:

```sh
elixir -e '
[plt, input] = System.argv()
:typer_core.run(%{
  mode: :show,
  no_spec: true,
  plt: String.to_charlist(plt),
  files: [String.to_charlist(input)]
}) |> IO.inspect(label: "API return")
' "$probe/elixir.plt" "$probe/bridge_without_specs.erl"
```

Compilation of this known fixture emits the two undefined-call warnings. The
bridge does not invoke `run/0`. Compiling arbitrary Elixir source may execute
module-body code or macros, so this probe is not a safe general-purpose parser
for untrusted input and does not satisfy the full source-analysis requirement.

## Primary References

- [TypEr command reference](https://www.erlang.org/doc/apps/dialyzer/typer_cmd.html).
- [OTP 29.2.1 TypEr core source](https://github.com/erlang/otp/blob/6c3c93a67d57d665c2fe204fcf587cb22eaf328f/lib/dialyzer/src/typer_core.erl): exported options, source selection, external-call removal, analysis, and output.
- [OTP 29.2.1 classic PLT loader](https://github.com/erlang/otp/blob/6c3c93a67d57d665c2fe204fcf587cb22eaf328f/lib/dialyzer/src/dialyzer_cplt.erl).
- [OTP 25 Dialyzer release notes](https://www.erlang.org/docs/25/apps/dialyzer/notes.html): introduction of `typer_core`.
- [Dialyzer analysis and specification interpretation](https://www.erlang.org/doc/apps/dialyzer/dialyzer_chapter.html).
- [Elixir 1.21.0-rc.0 Enumerable source](https://github.com/elixir-lang/elixir/blob/v1.21.0-rc.0/lib/elixir/lib/enum.ex): protocol types and membership support.

Web references were consulted on 2026-12-28. The local executable and pinned
source establish the probe versions; unversioned documentation may change.
