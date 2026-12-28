# Retrieving Declared Typespecs for the TypEr API

Date: 2026-12-28.

Status: Declared function and related type metadata retrieved from the installed
BEAM and checked against official source. Lean specifications and proofs are
not implemented by this investigation.

## Question and Finding

Before specifying the TypEr integration in Lean, can we readily obtain the
typespecs of the TypEr functions currently used by MissingSig's prototype?

**Yes, for the tested installation.** The current prototype directly uses one
TypEr entrypoint, `{ :typer_core, :run, 1 }`. Its declared specification and
the relevant local type definitions were retrieved successfully with
`Code.Typespec.fetch_specs(:typer_core)` and
`Code.Typespec.fetch_types(:typer_core)`. This retrieves existing declarations;
it does not ask TypEr to infer its own interface.

The official source declares:

```erlang
-spec run(opts()) -> ok.
```

An Elixir-style use of the exported remote type is:

```elixir
@spec run(:typer_core.opts()) :: :ok
```

This illustrates the TypEr function's declaration. It is not the specification
of the prototype's three-argument `run` function and is not an implementation
change to MissingSig.

This note complements the [shared TypEr prototype](recursive-typer-prototype.md)
and [variable-observation and call-result-lifting research](typer-variable-observation-and-call-result-lifting.md).
Those notes concern applying TypEr to caller code; this note concerns retrieving
the API declarations of TypEr itself.

## Target and Versions

The local probe used Elixir 1.21.0-rc.0, Erlang/OTP 29.2.1, ERTS 17.1.4,
Dialyzer 6.1, and Linux x86_64. The inspected OTP source is pinned to commit
`6c3c93a67d57d665c2fe204fcf587cb22eaf328f`.

`typer_core` exports `run/1` and the types `mode/0` and `opts/0`. Its module is
marked `moduledoc false` in the inspected source. The relevant source declaration
agrees with the specification retrieved from the installed BEAM.

The prototype also uses compilation and rendering functions from Elixir and
other OTP applications. Their complete typespec inventories were not collected
here. This first retrieval is scoped to the directly used TypEr entrypoint and
its related local type definitions.

## Retrieval Procedure

The retained script is `typer-api-typespec-retrieval/extract.exs`. From the
repository root, with the stated Elixir and OTP installation on `PATH`, run:

```sh
elixir docs/research/typer-api-typespec-retrieval/extract.exs
```

It fetches specs and types from the installed `typer_core` BEAM, selects the
`run/1` specification, and renders it using `Code.Typespec.spec_to_quoted` and
`Macro.to_string`. It similarly renders `mode/0`, `opts/0`, `files/0`, `io/0`,
and `printer/1` using `Code.Typespec.type_to_quoted`.

No PLT is needed for this metadata retrieval. The script does not invoke
`typer_core`, analyze the EOL example, execute a missing function, or load Lean.
The command completed with process exit status 0.

### Full Captured Output

The complete captured output is reproduced here so it is readable in ExDoc.
The accompanying JSON record also retains the command, environment, script
hash, and result.

```text
Function specification:
run(opts()) :: :ok

Related local type declarations:
type: mode() :: :show | :show_exported | :annotate | :annotate_in_place | :annotate_inc_files
type: opts() :: %{
  :mode => mode(),
  optional(:show_succ) => boolean(),
  optional(:no_spec) => boolean(),
  optional(:edoc) => boolean(),
  optional(:plt) => :file.filename(),
  optional(:trusted) => files(),
  optional(:files) => files(),
  optional(:files_r) => files(),
  optional(:macros) => [{atom(), term()}],
  optional(:includes) => files(),
  optional(:io) => io()
}
typep: files() :: [:file.filename()]
typep: io() :: %{debug: printer(_), info: printer(_), warn: printer(_), abort: printer(no_return())}
typep: printer(return) :: (:io.format(), [term()] -> return)
```

The `type` labels identify exported types in this rendering. `typep` identifies
unexported Erlang type definitions; these are local dependencies to understand,
not additional public remote-type APIs. The output is a rendering of Erlang
abstract type metadata, not a newly compiled Elixir module.

## What the Retrieved Types Describe

The currently used invocation has this shape:

```elixir
:typer_core.run(%{
  mode: :show,
  plt: String.to_charlist(plt_path),
  files: erlang_source_paths
})
```

| Declaration or field | Retrieved information | Relevant interpretation |
| --- | --- | --- |
| `run/1` | Takes `opts()` and normally returns `:ok`. | It does not return the inferred specifications as a structured report. |
| `mode` | Required by the declared map type; five mode atoms are listed. | The present prototype supplies `:show`. |
| `plt` | Optional field of type `file:filename()`. | The present prototype supplies a PLT path explicitly. The type does not establish that the PLT exists or is usable. |
| `files` | Optional field whose value is a list of filenames. | The prototype supplies generated Erlang source paths. The type alone does not establish readable, analyzable source or a nonempty effective target set. |
| Other options | Flags, trusted files, recursive paths, macros, includes, and output callbacks. | They belong to the broader API; the prototype does not currently configure them. |
| `io` callbacks | Debug, information, warning, and abort callbacks with format and argument inputs. | Their effects and termination behavior require more than an input/output type declaration. |

The type dependencies include local aliases and remote types such as
`file:filename()` and `io:format()`. A Lean representation must either model the
chosen supported subset explicitly or follow the relevant dependency
definitions. It should not silently equate every Erlang filename with a Lean
string. The current prototype converts paths to Erlang character lists.

## Acquisition Options and Critical Assessment

| Method | Benefit | Limitation or cost |
| --- | --- | --- |
| Read the matching official source | Supplies the declaration and surrounding behavior for review; useful even when BEAM metadata is unavailable. | Manual extraction can miss dependent types or drift from the installed version. Pin and compare versions. |
| Retrieve BEAM metadata with Code.Typespec | Demonstrated here; gives machine-readable declarations from the actual installation and convenient Elixir-style rendering. | Code.Typespec is marked `@moduledoc false`. Version compatibility and metadata availability must be checked. |
| Use lower-level BEAM abstract-code access | Can expose the underlying declaration attributes and reduce reliance on a particular renderer. | Requires handling Erlang abstract forms and debug metadata; no second independent extraction implementation was built in this investigation. |
| Infer a signature from the TypEr implementation | Could be a separate analysis experiment. | Unnecessary for acquiring an already declared interface, and an inferred type would not substitute for behavioral documentation or a Lean contract. Not used here. |

The practical approach for the present research is the demonstrated metadata
retrieval, checked against pinned official source. This is not a decision to
depend permanently on an undocumented API. The Elixir source explicitly allows
`:error` when the relevant abstract metadata cannot be retrieved; successful
retrieval on this installation is not a guarantee for every distribution.

## From Typespecs to a Lean Specification

The retrieved types provide a useful starting vocabulary, but do not constitute
a Lean behavioral specification. The following matters remain to be defined:

| Topic | Information still needed |
| --- | --- |
| Supported inputs | The intended option subset, source-language assumptions, path representation, and required file/PLT conditions. |
| Observable results | How printed type specifications, warnings, and generated artifacts are represented and related to the analyzed input. |
| Completion and failure | The meaning of normal return, diagnostics, exceptions, abort callbacks, and termination. |
| Correctness and trust | What TypEr-derived facts MissingSig assumes, which transformations or results it checks, and what properties the Lean model is intended to establish. |

In particular, the declared `:ok` return describes normal return values, not
totality or a postcondition that every printed candidate is an approved
MissingSig contract. The inspected source prints results through callbacks;
its default fatal-error path reaches `erlang:halt(1)` through the default abort
callback. That behavior was inspected in source, not triggered by this probe.
An eventual model must state how such behavior is represented or bounded by
its assumptions.

Starting with the currently used `:show`, `plt`, and `files` subset is a concrete
candidate for further specification work. Whether to narrow the formal model
that way, and how to justify imported TypEr results, remain design choices.
No Lean definition, checked theorem, wrapper selection, or additional runtime
dependency is established by this note.

## Evidence and Primary Sources

The `typer-api-typespec-retrieval/` directory contains the executable extraction
script and `observed-results.json`. The observed output is also included above;
opening the JSON file is not required to review the result in generated docs.

- [Pinned OTP TypEr core source](https://github.com/erlang/otp/blob/6c3c93a67d57d665c2fe204fcf587cb22eaf328f/lib/dialyzer/src/typer_core.erl): exports, declared types, the `run` specification, and output/error behavior.
- [Elixir 1.21.0-rc.0 typespec reader](https://github.com/elixir-lang/elixir/blob/v1.21.0-rc.0/lib/elixir/lib/code/typespec.ex): metadata retrieval and rendering, including the `:error` path and hidden-module status.

These sources were inspected for this investigation on 2026-12-28. AGENTS.md,
the fixed MissingSig implementation, existing tests, and earlier records remain
unchanged. The existing expected RED inference case was not rerun or altered
for this documentation and metadata-retrieval addition.
