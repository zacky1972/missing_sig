# SPDX-FileCopyrightText: 2027 University of Kitakyushu
# SPDX-License-Identifier: Apache-2.0

defmodule MissingSig.InferTypErProbeTest do
  use ExUnit.Case, async: true

  @source_path Path.expand("../../docs/research/prototypes/typer_probe.ex", __DIR__)
  @entrypoint {MissingSig.Prototypes.TypErProbe, :run, 3}

  # Recursive development use: analyze MissingSig's own TypEr prototype as text.
  # Its callees are implemented library functions. No candidate is needed for
  # an undefined function, and the unrelated EndOfLifeDate report must not leak.
  # This acceptance case is expected to remain RED against the fixed stub.
  # It is a control case, not evidence of successful missing-function inference.
  test "reports no undefined-function candidates for the TypEr prototype" do
    source = File.read!(@source_path)
    assert {:ok, report} = MissingSig.infer(source, entrypoint: @entrypoint)
    assert report.specs == %{}
  end
end
