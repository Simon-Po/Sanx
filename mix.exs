defmodule Sanx.MixProject do
  use Mix.Project

  def project do
    [
      app: :sanx,
      version: "0.1.0",
      elixir: "~> 1.19",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger],
      #TODO:<2>:
      mod: {Sanx.Application, [sentiment_words: [["trump"]]]}
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:ecto_sql, "~> 3.0"},
      {:postgrex, ">= 0.0.0"},
      {:jason, "~> 1.4"},
      {:websockex, "~> 0.5.1"},
      {:gen_stage, ">= 1.0.0"},
      {:afinn, "~> 0.3.0"},
      {:req, "~> 0.5.17"}
    ]
  end
end
