defmodule Sanx.DataCleaner do
  @moduledoc false
  # Producer-consumer that normalizes incoming text before forwarding it downstream.
  use GenStage

  def start_link(opts) do
    name = Keyword.get(opts, :name, __MODULE__)
    GenStage.start_link(__MODULE__, opts, name: name)
  end

  @impl true
  def init(opts) do
    handler = Keyword.fetch!(opts, :handler)

    {:producer_consumer, :ok,
     subscribe_to: [
       {handler, min_demand: 1, max_demand: 5}
     ]}
  end

  @impl true
  def handle_events(events, _from, state) do
    cleaned =
      events
      |> Stream.map(&clean_text/1)
      |> Stream.reject(&(&1 == ""))
      |> Stream.map(fn e -> String.split(e, " ") end)
      |> Enum.to_list()

    {:noreply, cleaned, state}
  end

  defp clean_text(nil), do: ""

  defp clean_text(text) do
    text
    |> to_string()
    |> String.downcase()
    |> String.replace(~r/[’']/, "")
    |> String.replace(~r/[^a-z0-9\s]/, " ")
    |> String.replace(~r/\s+/, " ")
    |> String.trim()
  end
end
