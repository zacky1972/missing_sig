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
      extras: ["README.md", "LICENSE.md"],
      formatters: ["html"],
      before_closing_head_tag: %{html: katex_html()}
    ]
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
