defmodule MissingSig.MixProject do
  use Mix.Project

  def project do
    [
      app: :missing_sig,
      version: "0.1.0",
      elixir: "~> 1.21-rc",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      name: "MissingSig",
      source_url: "https://github.com/zacky1972/missing_sig",
      docs: docs()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp deps do
    [
      {:ex_doc, "~> 0.40", only: :dev, runtime: false}
    ]
  end

  defp docs do
    [
      main: "readme",
      extras: documentation_extras(),
      groups_for_extras: [
        Overview: ["README.md", "LICENSE.md"],
        "Design Decisions": ~r"^docs/decision/",
        Research: ~r"^docs/research/",
        Issues: ~r"^docs/issues/"
      ],
      formatters: ["html"],
      before_closing_head_tag: %{html: katex_html()}
    ]
  end

  defp documentation_extras do
    # Register research notes here in creation order when they are added.
    # Keep notes from the same day in development order, not filename order.
    research_order = [
      "docs/research/typer-undefined-function-inference.md",
      "docs/research/existing-elixir-type-inference-tools.md",
      "docs/research/recursive-typer-prototype.md",
      "docs/research/typer-variable-observation-and-call-result-lifting.md",
      "docs/research/typer-api-typespec-retrieval.md",
      "docs/research/documentation-based-typer-contract.md",
      "docs/research/specbound-prior-work-and-research-position.md",
      "docs/research/specbound-client-perspective-specification-proposal.md",
      "docs/research/rubylemma-techniques-for-inference-and-validation.md",
      "docs/research/jev-assisted-inference-judgments.md",
      "docs/research/specbound-api-fit-for-typer-usage-verification.md"
    ]

    paths =
      [
        Path.wildcard("docs/decision/[0-9]*.md"),
        research_order,
        "docs/issues/issue-recording-policy.md",
        Path.wildcard("docs/issues/[0-9]*.md"),
        Path.wildcard("docs/**/*.md")
      ]
      |> List.flatten()
      |> Enum.filter(&File.regular?/1)
      |> Enum.uniq()

    ["README.md", "LICENSE.md" | Enum.map(paths, &documentation_extra/1)]
  end

  defp documentation_extra(path) do
    with [_, number] <- Regex.run(~r/^(\d+)-.+\.md$/, Path.basename(path)),
         [_, title] <- Regex.run(~r/^#\s+(.+)$/m, File.read!(path)) do
      {path, title: "#{number}. #{String.trim(title)}"}
    else
      _ -> path
    end
  end

  # Use ExDoc's documented KaTeX integration.
  defp katex_html do
    ~S"""
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.19.2/dist/katex.min.css" integrity="sha384-pHXqrv3W6LFGpC4ffQEL90CJmTBI3rdcCWFOTfFiHrD3lMEY5zC3v4hYBhS2YGIi" crossorigin="anonymous">
    <script defer src="https://cdn.jsdelivr.net/npm/katex@0.19.2/dist/katex.min.js" integrity="sha384-e3vlPAvhDRdkx+oYeJja1PD+npQ2/+zdMck4nH0/fqHOCK2iDt9S3/RYjeuZwKFJ" crossorigin="anonymous"></script>
    <script defer src="https://cdn.jsdelivr.net/npm/katex@0.19.2/dist/contrib/auto-render.min.js" integrity="sha384-bjyGPfbij8/NDKJhSGZNP/khQVgtHUE5exjm4Ydllo42FwIgYsdLO2lXGmRBf5Mz" crossorigin="anonymous"></script>
    <script>
      window.addEventListener("exdoc:loaded", () => {
        renderMathInElement(document.body, {
          delimiters: [
            {left: "$$", right: "$$", display: true},
            {left: "$", right: "$", display: false}
          ],
          ignoredClasses: ["katex"]
        });
      });
    </script>
    """
  end
end
