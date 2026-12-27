# Existing Elixir Tooling Around TypEr and Type Inference

Date: 2026-12-28.

Status: Source and package survey. No new dependency is selected or installed
in MissingSig by this research.

## Question and Search Boundary

Which existing Elixir libraries use TypEr, and can their functionality replace
or reduce MissingSig's planned work on undefined-function type candidates?

**A direct TypEr integration was confirmed in `rebar3_typer`, which is an
Erlang/rebar3 plugin, not an Elixir/Mix library.** In the inspected Elixir tools,
ElixirLS provides closely related success-typing suggestions using Dialyzer;
Dialyxir and Dialyzex manage Dialyzer checks; Typle queries compiler-related
types and performs its own best-effort expression analysis. These distinctions
matter: sharing type-analysis infrastructure does not mean a tool calls TypEr
or infers contracts for undefined functions.

Searches used the official Hex API with `typer`, `dialyzer`, and `type inference`,
ordinary web searches for Elixir/TypEr integration, and repository searches for
`typer_core`. The `typer` Hex query returned `rebar3_typer`, `typeracer`,
`typerefl`, and `typeri`. Only the first was identified as a TypEr wrapper;
the others describe different purposes. Broad Hex searches and indexed GitHub
searches are not exhaustive. In particular, an empty code-search result is not
proof that a package has never used TypEr in any release.

No dedicated Elixir TypEr wrapper meeting the undefined-callee requirement was
confirmed within this search. This is a survey finding, not a claim that none
can exist. See the [companion TypEr probes](typer-undefined-function-inference.md)
for executable evidence about the Discovery and Selection example itself.

## Compared Tools

Hex versions below are the package metadata observed on the research date.
Repository source observations concern the separately recorded commits, not
necessarily identical contents to the latest published package.

| Tool | Observed package/version | Confirmed mechanism | Relevance to MissingSig |
| --- | --- | --- | --- |
| `rebar3_typer` | Hex 0.1.1; MIT | Erlang plugin directly calls `typer_core:run/1`. | Demonstrates options, output callbacks, and build-tool integration; retains stock TypEr's scope. |
| ElixirLS | Language-server repository snapshot; no Hex release is asserted | Suggests contracts from Dialyzer PLT success typings and translates Erlang specifications into Elixir notation. | Strong precedent for rendering existing inference results; inspected path requires known modules/functions and source locations. |
| Dialyxir | Hex 1.4.9; Apache-2.0 | Mix integration invokes `:dialyzer.run/1` and processes warnings. | Useful PLT/checking workflow, but not a direct TypEr wrapper or missing-callee candidate generator. |
| Dialyzex | Hex 1.3.0; Apache 2.0 | Mix Dialyzer task with layered PLT preparation and warning handling. | Related infrastructure; no undefined-callee extraction facility established. |
| Typle | Hex 0.5.0; MIT | Reads compiled Elixir signatures and walks source expressions, with an optional unstable compiler integration. | Potentially useful source/type representations and known-call information; different engine and output purpose from TypEr and MissingSig. |

License labels are package metadata, not a completed assessment of every file
or transitive dependency. Reuse of source would require checking the relevant
licenses and interfaces at the selected revision.

## Direct Integration: rebar3_typer

The provider merges command options and project configuration, supplies
defaults including source paths and PLT selection, then calls
`typer_core:run/1`. Output callbacks adapt TypEr messages to rebar3 reporting.
This is a concrete example of avoiding a shell wrapper around the executable.

It targets Erlang source and the TypEr show/annotation workflow. The inspected
provider does not add Elixir parsing, reverse propagation of caller constraints
to missing functions, or MissingSig's conditions/assumptions report. Installing
it as an Erlang dependency would not create those capabilities. Its integration
pattern is useful even if the plugin itself is not adopted.

## Closest Elixir Precedent: ElixirLS

The inspected `SuccessTypings.suggest_contracts/2` enumerates PLT modules,
finds their source files, and selects functions without existing contracts.
For each PLT entry it constructs a function type with `:erl_types.t_fun/2`
and formats a signature with `:dialyzer_utils.format_sig/1`. The selection
also requires a real source location for the function.

The code-lens `ContractTranslator` then parses an Erlang specification,
converts it to an Elixir AST, adjusts type forms, and renders Elixir syntax.
Its module is hidden from public documentation and uses vendored translation
internals. This is evidence of an available approach, not a stable standalone
dependency API or a demonstrated drop-in component for MissingSig.

For the example, suggesting the defined `run/0` contract would still leave
`list_product_ids/0` and `fetch_and_parse/1` without inferred contracts.
Reformatting `run() -> {'ok',_}` cannot recover the missing membership
condition or decide how to generalize `"elixir"`.

Potential reuse is therefore the rendering pattern, source-location handling,
and extraction of known-function information. Depending on an entire language
server merely for translation would add scope and dependency costs. No such
dependency is selected, and this survey did not execute ElixirLS on the fixture.

## Dialyxir and Dialyzex

Dialyxir's inspected runner calls `:dialyzer.run/1`, measures its duration,
and formats or filters the resulting warnings. Dialyzex documents layered
PLTs for OTP, Elixir, and dependencies, plus CI-oriented warning behavior.
These are useful examples for integrating an established analyzer into Mix.

Neither the inspected entrypoints nor the documented purposes establish
reverse inference for unknown functions. Calling either tool a TypEr wrapper
would conflate related but different workflows. Adding one to MissingSig can
support later implementation verification, but does not implement its product
functionality. No package installation or runtime comparison of these wrappers
was performed as part of this survey.

## Adjacent Alternative: Typle

Typle exposes APIs such as `signatures/1`, `return_type/3`,
`types_for_file/1`, and `type_at/3`. Its source-based analysis need not be
reduced to a compiled-BEAM-only tool: the inspected walker parses/expands files
and tracks expressions, and it can resolve same-file defined functions.
However, known remote calls consult built-in rules or a signature store backed
by available modules. The inspected store returns `dynamic()` when lookup
fails, rather than constructing a contract for that missing target.

This differs from MissingSig's desired output. Recognizing the literal
`"elixir"` or reporting an expression as `dynamic()` does not, by itself,
project `{:ok, product_ids}` and later membership use back onto the return
candidate of `list_product_ids/0`. That projection still needs an explicit
model and evidence.

Typle also depends in part on internal Elixir checker data and offers an
explicitly unstable compiler-replay layer. Its own documentation describes
best-effort results and blind spots. Reusing its type structures or source
walker might reduce work, but compatibility with the chosen Elixir version,
source expansion behavior, and MissingSig's required constraint direction
would need a separate probe. This research inspects source; it does not claim
that Typle was run on this fixture or that its limitations are an impossibility
result for extensions.

## Critical Reuse Comparison

| Option | Caller value | Effort, assumptions, and failure behavior |
| --- | --- | --- |
| Adopt a TypEr wrapper as the whole solution | Existing function annotations and analyzer integration are readily understandable. | Does not supply the missing-callee reports in the observed stock TypEr path. Source bridging and PLTs remain necessary. |
| Reuse an ElixirLS-style typing-to-spec translation | Avoids treating Erlang syntax rendering as a new research problem. | A formatted result is useful only after the right candidate exists. Hidden/vendored interfaces and language-server dependencies require assessment. |
| Use Dialyxir or Dialyzex for checks | Familiar Mix commands and diagnostic management support verification of future implementation. | Their warnings are not MissingSig's candidate report. This adds checking infrastructure, not the requested inference feature. |
| Investigate Typle as a source/type-information component | Expression positions, known-call types, and an Elixir type representation may be useful. | A source-level backward constraint layer and candidate aggregation are still unestablished; internal formats and macro expansion add maintenance and execution assumptions. |
| Keep a small MissingSig-specific constraint layer and reuse components selectively | Keeps undefined calls, successful-path requirements, conditions, and explicit generalization at the center. | Requires precise supported semantics and validation examples. Reuse should be demonstrated on a concrete obligation before dependencies are selected. |

The evidence supports keeping MissingSig's distinctive requirement explicit:
derive candidates for **undefined callees from their callers**. Existing tools
may provide known-function facts, representations, formatting, or verification.
No surveyed tool has been demonstrated here to deliver the complete requested
report unchanged. Neither a broad new type checker nor a fork of all Dialyzer
internals is justified by this finding alone. The next design choice remains
open for developer review.

## Source Snapshot and Primary References

The accompanying `typer-undefined-function-inference/library-survey.json`
records Hex results and repository commit identities. Source claims above use
these inspected paths:

- [rebar3_typer provider](https://github.com/AdRoll/rebar3_typer/blob/e5973433f07ef1a375053dc189c42be7934e7b02/src/rebar3_typer_prv.erl), and [Hex package](https://hex.pm/packages/rebar3_typer).
- [ElixirLS success-typing suggestions](https://github.com/elixir-lsp/elixir-ls/blob/45d989acb01e0cedc8ada2b03cc2b7cd06319f36/apps/language_server/lib/language_server/dialyzer/success_typings.ex).
- [ElixirLS specification translator](https://github.com/elixir-lsp/elixir-ls/blob/45d989acb01e0cedc8ada2b03cc2b7cd06319f36/apps/language_server/lib/language_server/providers/code_lens/type_spec/contract_translator.ex).
- [Dialyxir runner](https://github.com/jeremyjh/dialyxir/blob/29543f330f5dee28380246e8419e8fe8efb36010/lib/dialyxir/dialyzer.ex), and [Hex package](https://hex.pm/packages/dialyxir).
- [Dialyzex README](https://github.com/Comcast/dialyzex/blob/8de48c973e55e049659353c757f0bca127ce82db/README.md), [Mix task](https://github.com/Comcast/dialyzex/blob/8de48c973e55e049659353c757f0bca127ce82db/lib/mix/tasks/dialyzer.ex), and [Hex package](https://hex.pm/packages/dialyzex).
- [Typle README](https://github.com/Oeditus/typle/blob/16f17a5e29b6729a90f3fadc2fa88a8c5dd2ef86/README.md), [inference walker](https://github.com/Oeditus/typle/blob/16f17a5e29b6729a90f3fadc2fa88a8c5dd2ef86/lib/typle/inference/expr.ex), [signature store](https://github.com/Oeditus/typle/blob/16f17a5e29b6729a90f3fadc2fa88a8c5dd2ef86/lib/typle/signature_store.ex), and [Hex package](https://hex.pm/packages/typle).
- [Hex search API](https://hex.pm/api/packages?search=typer&sort=name).

The recorded tool comparisons are documentation/source observations unless
explicitly identified as local executable probes in the companion note.
