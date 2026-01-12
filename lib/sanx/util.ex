defmodule Sanx.Util do
  def producer_buffer_size() do
    state = :sys.get_state(Sanx.DataHandler)
    state.buffer |> GenStage.Buffer.estimate_size() |> IO.puts()
  end
end
