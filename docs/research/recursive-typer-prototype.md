# A Minimal TypEr Prototype and Recursive MissingSig Use

Date: 2026-12-28.

Status: Initial prototype and recursive control case implemented on `dev`.
Both TypEr invocations completed. The new MissingSig acceptance test is RED;
the five existing tests passed. Inference and certification remain unimplemented.

The captured outputs below are included in this page so they can be read in
ExDoc without opening the JSON evidence file. The two TypEr runs analyze input
source; the ExUnit run executes tests. They are separate observations.

| Recorded input or command | Result on this page |
| --- | --- |
| Discovery and Selection source (`discovery`) | [Full captured output](#captured-output-discovery-source) |
| New recursive test source (`recursive_test`) | [Full captured output](#captured-output-recursive-test-source) |
| `mix test --seed 0` | [Full test-execution output](#captured-output-mix-test) |

The five existing acceptance tests were executed by ExUnit, but their source
file was not separately analyzed by this TypEr prototype in this iteration.

## Purpose and Working Branch

Following [decision 0006](../decision/0006-develop-recursive-typer-prototypes-on-dev.md),
start with a small Elixir prototype that obtains TypEr results from the current
code, then record MissingSig needs arising in this work as executable cases.
Apply the same prototype to those test cases and share the processing path.

The work started from MissingSig commit
`de655fef26190051c49e398fb28dcbf71aea650942e780e1ed610833c7d640c1`.
The developer reported creating `dev` locally. A separate local `dev` worktree
was created for this work; no remote branch, commit, merge, or push was made.
AGENTS.md, the fixed inference stub, and earlier records are preserved.

## The Executable Prototype

The actual module is at `docs/research/prototypes/typer_probe.ex`:

```elixir
MissingSig.Prototypes.TypErProbe.run(source_path, plt_path, output_directory)
```

It compiles the supplied Elixir file for debug forms, renders those forms as
Erlang source in the output directory, and calls `:typer_core.run/1` in show
mode. TypEr prints its results and returns `:ok` on the observed paths.
Existing source specifications are retained. Unlike the earlier diagnostic
control, this prototype does not remove `spec` attributes.

The input source file is unchanged. There is no manual transcription of its
calling sequence, replacement implementation, or mock for an undefined callee.
The compilation bridge is necessary because the earlier direct CLI probes did
not accept Elixir source or BEAM files as TypEr input.

The earlier `typer-undefined-function-inference/prepare.exs` is preserved as a
historical research artifact. The active path for both new invocations is the
single `TypErProbe.run/3` implementation. The bridge logic is factored into that
parameterized module; no separate analyzer is copied into the recursive case.
Further refactoring should follow concrete additional uses.

This is a prototype, not a selected production wrapper or certified component.
Compilation can execute module-body code, macros, or load hooks. Use reviewed
inputs. The observed runs do not call the scenario's `run/0` or execute the new
test body during TypEr analysis.

## Prerequisites and Invocation

The observed toolchain was Elixir 1.21.0-rc.0, Erlang/OTP 29.2.1, ERTS 17.1.4,
and TypEr/Dialyzer 6.1 on Linux x86_64. The PLT is the Elixir-aware PLT from the
[earlier investigation](typer-undefined-function-inference.md#probe-environment-and-controls).
Its build emitted the already-recorded warnings; it is not described as clean.
The selected PLT omits MissingSig and ExUnit.

Use an OTP installation that includes Dialyzer and syntax_tools. From the
repository root on `dev`, compile the current application so the second probe
can load the existing `MissingSig` module:

```sh
mix compile
```

This prepares the existing application for loading; it is not a separate type
checking acceptance gate. Set `TYPER_PLT` to the actual PLT path before running
the following commands. The local runs used `ERL_FLAGS='+S 4:4'` and made the
Elixir installation available through `ERL_LIBS` as in the earlier research.

### Original Discovery and Selection Source

```sh
elixir -pa _build/dev/lib/missing_sig/ebin \
  -r docs/research/prototypes/typer_probe.ex -e '
result = MissingSig.Prototypes.TypErProbe.run(
  "test/fixtures/end_of_life_date/discovery_and_selection.ex.txt",
  System.fetch_env!("TYPER_PLT"),
  "_build/typer_probe/discovery_and_selection"
)
IO.inspect(result, label: "TypEr return")
'
```

Observed exit status: 0. Compilation reported the two undefined EndOfLifeDate
calls. TypEr listed those two MFAs as unknown and printed the caller's
specification, including:

```erlang
-spec run() -> {'ok',term()}.
```

The retained source already specifies this successful return shape. Its
appearance is not evidence of a newly inferred contract for either missing
callee. The observed API return was `:ok`; no scenario execution is claimed.

### Captured Output: Discovery Source

Recorded process exit status: `0`. The following is the full
captured output, with the repository path normalized to `<repository>` as in
the retained JSON record.

```text
    warning: EndOfLifeDate.list_product_ids/0 is undefined (module EndOfLifeDate is not available or is yet to be defined). Make sure the module name is correct and has been specified in full (or that an alias has been defined)
    │
 27 │     {:ok, product_ids} = EndOfLifeDate.list_product_ids()
    │                                        ~
    │
    └─ test/fixtures/end_of_life_date/discovery_and_selection.ex.txt:27:40: EndOfLifeDate.Proposals.DiscoveryAndSelection.run/0

    warning: EndOfLifeDate.fetch_and_parse/1 is undefined (module EndOfLifeDate is not available or is yet to be defined). Make sure the module name is correct and has been specified in full (or that an alias has been defined)
    │
 30 │     {:ok, data} = EndOfLifeDate.fetch_and_parse(product_id)
    │                                 ~
    │
    └─ test/fixtures/end_of_life_date/discovery_and_selection.ex.txt:30:33: EndOfLifeDate.Proposals.DiscoveryAndSelection.run/0

 Unknown functions: [{'Elixir.EndOfLifeDate',fetch_and_parse,1},
                     {'Elixir.EndOfLifeDate',list_product_ids,0}]

%% File: "<repository>/_build/typer_probe/discovery_and_selection/Elixir.EndOfLifeDate.Proposals.DiscoveryAndSelection.erl"
%% -----------------------------------------------------------------------------------------------------------------------------------------------------------
-spec '__info__'('attributes' | 'compile' | 'functions' | 'macros' | 'md5' | 'exports_md5' | 'module' | 'deprecated' | 'struct') -> any().
-spec run() -> {'ok',term()}.
-spec module_info() -> [{'attributes' | 'compile' | 'exports' | 'md5' | 'module' | 'native',_}].
-spec module_info('attributes' | 'compile' | 'exports' | 'functions' | 'md5' | 'module' | 'native' | 'native_addresses' | 'nifs') -> any().
TypEr return: :ok
```

## Recursive MissingSig Use and the New RED Case

During development, the prototype itself becomes a concrete source input for
MissingSig. This asks whether the returned report corresponds to the code
being developed rather than the original EOL example:

```elixir
source = File.read!("docs/research/prototypes/typer_probe.ex")

{:ok, report} =
  MissingSig.infer(source,
    entrypoint: {MissingSig.Prototypes.TypErProbe, :run, 3}
  )
```

The prototype uses implemented Elixir and Erlang library functions; it introduces
no undefined helper API. Availability checks for its explicit library callees
succeeded in the probe environment. For this case, the expected `report.specs`
is `%{}`: there are no undefined-function candidates to report. In particular,
the report must not contain the unrelated EndOfLifeDate functions.

The actual stub returned both original EndOfLifeDate candidates, their original
membership condition, and the `"elixir"` generalization assumption. Inspection
of `infer/2` confirms the cause: it ignores the source and options and returns
a constant report. This is a MissingSig behavior gap, separate from whether
TypEr itself can analyze the new code.

The executable acceptance case is
`test/missing_sig/infer_typer_probe_test.exs`. It supplies the actual prototype
source as text and asserts `report.specs == %{}`. It neither loads the prototype
nor runs TypEr as part of `mix test`, so that assertion does not need a PLT.
The ordinary suite still checks the original fixture separately.

This first recursive case is a **no-undefined-target control**. It does not yet
exercise a new nonempty missing-function signature, infer the prototype's own
public specification, or demonstrate working bootstrapping. No undefined helper
was invented solely to produce a recursive case. Add further cases when actual
development requires them.

### Observed Test Result

```sh
mix test --seed 0
```

Observed exit status: 2; five tests passed and the new test failed. The failing
assertion compared the two fixed EndOfLifeDate entries with `%{}`. Preserve
this RED result on `dev`; the stub was not changed, the assertion was not
weakened, and the test was not skipped to obtain GREEN.

### Captured Output: mix test

This is the actual ExUnit execution log, not TypEr output. Recorded process
exit status: `2`.

```text
Compiling 1 file (.ex)
Generated missing_sig app
Running ExUnit with seed: 0, max_cases: 8



  1) test reports no undefined-function candidates for the TypEr prototype (MissingSig.InferTypErProbeTest)
     test/missing_sig/infer_typer_probe_test.exs:15
     Assertion with == failed
     code:  assert report.specs == %{}
     left:  %{
              {EndOfLifeDate, :fetch_and_parse, 1} => "@spec fetch_and_parse(binary()) :: {:ok, term()}",
              {EndOfLifeDate, :list_product_ids, 0} => "@spec list_product_ids() :: {:ok, Enumerable.t()}"
            }
     right: %{}
     stacktrace:
       test/missing_sig/infer_typer_probe_test.exs:18: (test)

.....
Finished in 0.03 seconds (0.03s async, 0.00s sync)

Result: 5/6 passed
Failed: 1 test
```

## Applying the Same Prototype to the Test Code

Use the same module, with the new test file as its input:

```sh
elixir -pa _build/dev/lib/missing_sig/ebin \
  -r docs/research/prototypes/typer_probe.ex -e '
ExUnit.start(autorun: false)
result = MissingSig.Prototypes.TypErProbe.run(
  "test/missing_sig/infer_typer_probe_test.exs",
  System.fetch_env!("TYPER_PLT"),
  "_build/typer_probe/recursive_test"
)
IO.inspect(result, label: "TypEr return")
'
```

`ExUnit.start(autorun: false)` permits compilation of the ExUnit module without
automatically running its tests at VM exit. This step analyzes the test source;
the separate `mix test` command above executes the assertion.

Observed exit status: 0; TypEr returned `:ok` and printed specifications for
the compiled test and generated support functions. Its unknown-function list
contained `{MissingSig, :infer, 2}` and three ExUnit functions. These functions
are not absent implementations: they are outside this PLT's knowledge.
With the documented code path, compilation did not warn that MissingSig was
unavailable. Do not interpret TypEr's unknown list as a definitive list of
undefined functions.

The printed test-function type had an `:ok` return. This does not establish
that its assertion passes; the actual test execution was RED. The probe
neither derived MissingSig's required report nor certified the test or analyzer.

### Captured Output: Recursive Test Source

Recorded process exit status: `0`. The following is the full
captured output, with the repository path normalized to `<repository>` as in
the retained JSON record.

```text
 Unknown functions: [{'Elixir.ExUnit.AssertionError',exception,1},
                     {'Elixir.ExUnit.Assertions','__pins__',1},
                     {'Elixir.ExUnit.Assertions',assert,2},
                     {'Elixir.MissingSig',infer,2}]

%% File: "<repository>/_build/typer_probe/recursive_test/Elixir.MissingSig.InferTypErProbeTest.erl"
%% -----------------------------------------------------------------------------------------------------------------------------------
-spec '__info__'('attributes' | 'compile' | 'functions' | 'macros' | 'md5' | 'exports_md5' | 'module' | 'deprecated' | 'struct') -> any().
-spec '__ex_unit__'() -> #{'__struct__':='Elixir.ExUnit.TestModule', 'file':=<<_:728>>, 'name':='Elixir.MissingSig.InferTypErProbeTest', 'parameters':=#{}, 'setup_all?':='false', 'state':='nil', 'tags':=#{}, 'tests':=[#{'__struct__':='Elixir.ExUnit.Test', 'case':='Elixir.MissingSig.InferTypErProbeTest', 'description':=<<_:552>>, 'logs':=<<>>, 'module':='Elixir.MissingSig.InferTypErProbeTest', 'name':='test reports no undefined-function candidates for the TypEr prototype', 'parameters':=map(), 'state':='nil', 'tags':=map(), 'time':=0},...]}.
-spec '__ex_unit__'('config') -> #{'async?':='true', 'group':='nil', 'parameterize':='nil'}.
-spec '__ex_unit__'('setup' | 'setup_all',_) -> any().
-spec 'test reports no undefined-function candidates for the TypEr prototype'(_) -> 'ok'.
-spec module_info() -> [{'attributes' | 'compile' | 'exports' | 'md5' | 'module' | 'native',_}].
-spec module_info('attributes' | 'compile' | 'exports' | 'functions' | 'md5' | 'module' | 'native' | 'native_addresses' | 'nifs') -> any().
TypEr return: :ok
```

## Diagnostic Comparisons and Choices

An initial invocation through `mix run --no-start` failed before TypEr analysis:
the compiler and runtime could not find `erl_syntax`, `erl_prettypr`, and
`typer_core`. These modules exist in the installed OTP distribution. Mix's
default code-path pruning removed undeclared applications; the project declares
only Logger as an extra application and has no analyzer dependency.

Running the unchanged prototype with the ordinary `elixir` launcher made those
installed modules available and completed the analysis. This is a controlled
invocation comparison, not a change to the application's runtime dependencies
or warning policy. A separate initial plain-Elixir test-source probe omitted
MissingSig's BEAM path and emitted an unavailable-module warning; the canonical
commands above explicitly load the compiled existing application.

| Choice | Benefit and limitation |
| --- | --- |
| Ordinary `elixir` launcher with explicit application BEAM path | Selected for this prototype. Exposes installed OTP analysis modules and keeps application configuration unchanged. The developer must supply a suitable PLT and compile the existing application for the test-source probe. |
| Mix launcher with declared analyzer applications or another explicit path arrangement | Could support later integration, but changes configuration or invocation requirements. No production integration is selected by this prototype. |
| One parameterized prototype for both sources | Keeps compilation, rendering, and TypEr invocation common. It retains compile-time execution assumptions and does not yet handle arbitrary source or structured TypEr reports. |
| Source-specific copies of the analyzer | Easy to edit independently, but makes results harder to compare and duplicates the bridge. Not used. |

No wrapper comparison is reopened or concluded here. The exported Erlang API
is used to keep this experimental Elixir path small. Unexpected integration
failures and future remedies still follow AGENTS.md; the deliberately RED
inference case is preserved under the developer's explicit direction.

## Retained Evidence and Scope

The full canonical TypEr outputs and ExUnit failure log are reproduced above.
`recursive-typer-prototype/observed-results.json` also retains normalized command
records and outputs, including the unsuccessful invocation comparisons, the
canonical two TypEr runs, recursive stub output, availability checks, and the
test result. Generated Erlang sources remain under `_build/typer_probe/` and
are not delivered as application source. PLTs and installed toolchains are
also excluded.

The shared prototype, new source-dependent acceptance case, and recorded RED
result implement the first iteration of decision 0006. Further recursive
cases, inference rules, wrapper selection, and machine-checked guarantees are
remaining work. AGENTS.md remains unchanged as directed.
