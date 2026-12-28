# Do Not Use Lynx to Obtain a Formal Specification of typer_core

Date: 2026-12-28.

Status: Accepted. Lynx is not adopted for obtaining the formal specification
of `typer_core` in this project.

## Context and Evidence

After [retrieving TypEr's declared typespecs](../research/typer-api-typespec-retrieval.md),
the developer requested a trial of Lynx on `{ :typer_core, :run, 1 }` as a step
toward a Lean specification.

The probe used Lynx commit `e7146dad51c61b0c54799ac1e0db5cda5c3e28f8`
(application version 0.4.0), Erlang/OTP 29.2.1, and Elixir 1.21.0-rc.0.
The invocation had this form:

```elixir
Lynx.translate([{:typer_core, :run, 1}], output_directory, cache: false)
```

The target module was available, but translation failed with process exit
status 1 and the following diagnostic excerpt:

```text
** (CompileError) io.erl:1710: unsupported built-in function :erlang.group_leader/0
    typer_core.erl:1054: :io.format/2
```

The inspected dependency path is `typer_core`'s output formatter, then
`io:format/2`, then the default output's `erlang:group_leader/0` call. No Lean
source files were generated. Only Lynx's Elixir/Erlang translation frontend
was compiled for this preflight; Lean was not installed or built, and this
failure occurred before any Lean invocation. No target execution, law, proof,
cutoff, or replacement implementation was used.

The subsequent scope review found that this is more than an isolated missing
BIF. In [Lynx issue 104](https://github.com/josevalim/lynx/issues/104),
[Jose Valim's response](https://github.com/josevalim/lynx/issues/104#issuecomment-7894222155)
states that file operations are unlikely to be supported and recommends
extracting filesystem logic from the logic to be proved. The issue is closed
as `not_planned`. The [Lynx README](https://github.com/josevalim/lynx/blob/e7146dad51c61b0c54799ac1e0db5cda5c3e28f8/README.md#getting-started-with-laws)
also excludes proofs involving external systems through network sockets or
I/O ports. These sources were checked on 2026-12-28.

## Decision

Do not use Lynx as the means of obtaining a formal specification of
`typer_core`. The observed translation failure and the documented external-I/O
scope make this route unsuitable for the intended task. Do not pursue it as
the project's method for deriving that specification.

The conclusion is a project design decision based on the tested entrypoint and
Lynx's stated scope. It is not a theorem that every function in `typer_core`
or every future Lynx version is untranslatable.

## Options and Consequences

| Option | Assessment |
| --- | --- |
| Translate `typer_core` through Lynx to obtain its formal specification | Reuses an existing translator, but the trial stops at an I/O dependency and the intended external-I/O behavior lies outside Lynx's stated scope. Rejected for this task. |
| Extend Lynx's external-I/O model or remove dependencies merely to pass translation | Expands the work beyond the intended specification task or changes the modeled behavior. A cutoff would require the excluded dependency to be unreachable for successful-return proofs; no such argument was established. Not selected. |
| Reject this route and evaluate another way to describe TypEr's contract | Selected. Makes the boundary explicit and avoids building the specification process around this unsupported path. An alternative method still requires separate investigation and developer review. |

[Decision 0005](0005-reuse-typer-and-build-certified-missing-function-inference.md)
continues to establish TypEr reuse and certified MissingSig processing for the
missing capabilities. This decision narrows how the external TypEr component's
specification will be obtained; it does not abandon that architecture or select
an alternative specification method.

The retrieved typespecs remain useful interface evidence, but they are not a
complete behavioral specification or a proof of TypEr. The treatment of TypEr's
I/O, imported analysis facts, and trusted behavior remains to be specified.
Lynx's suitability for other supported MissingSig verification tasks is a
separate question. AGENTS.md and earlier records are preserved.
