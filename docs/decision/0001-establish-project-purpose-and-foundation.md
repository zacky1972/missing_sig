# Establish Project Purpose and Foundation

Date: 2026-12-26

Status: Accepted; this record documents the existing project setup.

## Context

MissingSig was created as a separate OSS following the EndOfLifeDate research
on recovering candidate signatures from calls to undefined functions. The
generated project initially contained a placeholder description and a hello
function and test unrelated to that purpose.

## Decision

Develop MissingSig as an Elixir project for inferring candidate input and
output types of undefined functions from their use in caller code. Those
functions need not have implementations or mocks. Keep assumptions and
information not determined by the caller explicit.

Adopt the EndOfLifeDate development process in AGENTS.md, with the title and
purpose adapted to MissingSig. Keep the README and module documentation in
English, describing the intended analysis and its unimplemented status. Remove
the generated hello function and test; retain the doctest declaration and
ExUnit test helper.

Use Apache License 2.0 with the copyright notice
`Copyright 2027 University of Kitakyushu`. Include the license text and its
Markdown documentation page.

Use ExDoc as a development-only dependency. Generate the README and license
pages, and enable its documented KaTeX integration through an HTML hook without
adding a separate npm project. Keep the README focused on the description
and license.

## Options and Consequences

| Option | Assessment |
| --- | --- |
| Retain the generated scaffold documentation and example | Requires little initial editing, but describes behavior unrelated to the intended analysis. Not selected. |
| Describe the project explicitly and keep a minimal foundation | Makes the purpose, development status, license, and documentation approach reviewable. Requires maintaining those statements as development proceeds. Selected. |

The project foundation does not establish an inference algorithm, supported
syntax, or a completed verification backend.
