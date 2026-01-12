defmodule Sanx.SentimentServer do
  @moduledoc false
  # Starts the local Python sentiment API alongside the Elixir app.
  use GenServer
  require Logger

  @host {127, 0, 0, 1}

  def start_link(opts), do: GenServer.start_link(__MODULE__, opts, name: __MODULE__)

  @impl true
  def init([port: port] = opts) do

    if port_in_use?(@host, port) do
      Logger.info("Sentiment service already running on #{@host |> :inet.ntoa}:#{port}, skipping local start")
      :ignore
    else
      workdir = Keyword.get(opts, :cd, File.cwd!())

      cmd =
        Keyword.get(
          opts,
          :cmd,
          "source venv/bin/activate && exec python3 sentiment_server.py"
        )

      Logger.info("Starting Python sentiment service in #{workdir}")

      port =
        Port.open({:spawn_executable, "/bin/bash"}, [
          {:args, ["-c", cmd]},
          {:cd, workdir},
          :binary,
          :exit_status,
          :stderr_to_stdout,
          :use_stdio
        ])

      {:ok, %{port: port}}
    end
  end

  @impl true
  def handle_info({_port, {:data, data}}, state) do
    IO.binwrite(data)
    {:noreply, state}
  end

  def handle_info({_port, {:exit_status, status}}, state) do
    Logger.warning("Python sentiment service exited with status #{status}")
    {:stop, {:shutdown, status}, state}
  end

  @impl true
  def terminate(_reason, %{port: port}) when is_port(port) do
    Port.close(port)
    :ok
  end

  def terminate(_reason, _state), do: :ok

  defp port_in_use?(host, port) do
    case :gen_tcp.connect(host, port, [:binary, active: false], 200) do
      {:ok, socket} ->
        :gen_tcp.close(socket)
        true

      {:error, _} ->
        false
    end
  end
end
