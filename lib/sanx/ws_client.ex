defmodule Sanx.WsClient do
  use WebSockex

  def start_link(opts) do
    url = Keyword.fetch!(opts, :url)
    handler = Keyword.fetch!(opts, :handler)
    name = Keyword.get(opts, :name, __MODULE__)

    IO.puts "WS client started"
    WebSockex.start_link(url, __MODULE__, handler, name: name)
  end

  def handle_frame({:text, msg}, handler) do
    Sanx.DataHandler.send_raw_data(msg, handler)
    {:ok, handler}
  end

  # def handle_cast({:send, {type, msg} = frame}, state) do
  #   IO.puts("Sending #{type} frame with payload: #{msg}")
  #   {:reply, frame, state}
  # end

end
