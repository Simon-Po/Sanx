defmodule Sanx.DataHandler do
  use GenStage

  def start_link(opts \\ []) do
    IO.puts("DataHandler started")
    name = Keyword.get(opts, :name, __MODULE__)
    GenStage.start_link(__MODULE__, [], name: name)
  end

  @impl true
  def init(initial_state) do
    {:producer, initial_state}
  end

  def send_raw_data(raw_data, handler \\ __MODULE__) do
    GenStage.cast(handler, {:data, raw_data})
  end

  @impl true
  def handle_cast({:data, raw_data}, state) do
    {:ok, json_data} = Jason.decode(raw_data)

    if filter_langs(json_data) do
      text = get_in(json_data, ["commit", "record", "text"]) || ""
      {:noreply, [text], state}
    else
      {:noreply, [], state}
    end
  end

  def filter_langs(json_data) do
    case get_in(json_data, ["commit", "record", "langs"]) do
      [lang] when lang in ["en", "en-US"] -> true
      _ -> false
    end
  end

  @impl true
  def handle_demand(demand, state) when demand > 0 do
    #IO.puts("Got demand of #{demand}")
    {:noreply, [], state}
  end
end
