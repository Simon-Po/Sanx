defmodule Sanx.DataConsumerPrinter do
  use GenStage
  require Logger

  @table_name :word_counts
  @sentiment_url "http://127.0.0.1:8000/sentiment"
  @sentiment_retries 5
  @sentiment_retry_ms 200

  @spec start_link(any()) :: :ignore | {:error, any()} | {:ok, pid()}
  def start_link(opts) do
    sentiment_words = Keyword.fetch!(opts, :sentiment_words)
    cleaners = Keyword.fetch!(opts, :cleaners)

    GenStage.start_link(__MODULE__, {[], 0, sentiment_words, cleaners})
  end

  def init(initial_state) do
    case :ets.whereis(@table_name) do
      :undefined ->
        :ets.new(@table_name, [
          :set,
          :named_table,
          :public,
          read_concurrency: true,
          write_concurrency: true
        ])

      _ ->
        :ok
    end

    {:consumer, initial_state,
     subscribe_to:
       Enum.map(elem(initial_state, 3), fn cleaner ->
         {cleaner, min_demand: 1, max_demand: 1000}
       end)}
  end

  def handle_events(events, _from, {sentiments, avg, sentiment_words, cleaners}) do
    # Enum.each(events,fn event -> Enum.each(event,fn e -> :ets.update_counter(@table_name, e,{2,1}) end) end)
    {new_sentiments, new_avg} =
      Enum.reduce(events, {sentiments, avg}, fn event, {acc_sents, acc_avg} ->
        if Enum.any?(sentiment_words, fn a -> a in event end) do
          string = Enum.join(event, " ")
          score = get_score(string)
          updated = acc_sents ++ [score]
          updated_avg = average(updated)

          if true do
            IO.puts("")
            IO.puts("---------------------")
            IO.puts(Enum.join(sentiment_words, " "))
            IO.puts("---------------------")
            IO.puts(string)
            IO.puts("")
            IO.puts("Sentiment:         #{score}")
            IO.puts("Average sentiment: #{updated_avg}")
            IO.puts("")
          else
            IO.puts("#{hd(sentiment_words)}: #{updated_avg}")
          end

          {updated, updated_avg}
        else
          {acc_sents, acc_avg}
        end
      end)

    {:noreply, [], {new_sentiments, new_avg, sentiment_words, cleaners}}
  end

  def average(list) when is_list(list) and length(list) > 0 do
    Enum.sum(list) / length(list)
  end

  def get_score(string) do
    case post_with_retry(string, @sentiment_retries) do
      {:ok, %{"label" => _label, "score" => _score} = body} ->
        normalized_sentiment(body)

      {:error, reason} ->
        Logger.warning("Sentiment service unavailable: #{inspect(reason)}")
        0.0
    end
  end

  defp post_with_retry(_string, 0), do: {:error, :max_retries}

  defp post_with_retry(string, attempts_left) do
    case Req.post(@sentiment_url, json: %{text: string}) do
      {:ok, %Req.Response{body: body}} ->
        {:ok, body}

      {:error, reason} ->
        Process.sleep(@sentiment_retry_ms)
        post_with_retry(string, attempts_left - 1)
    end
  end

  def normalized_sentiment(%{"label" => label, "score" => score}) do
    case String.upcase(label) do
      "POSITIVE" -> score
      "NEGATIVE" -> -score
      "NEUTRAL" -> 0
    end
  end
end




defmodule Sanx.DataConsumerDb do
  use GenStage
  require Logger

  @sentiment_url "http://127.0.0.1:8000/sentiment"
  @sentiment_retries 5
  @sentiment_retry_ms 200

  @spec start_link(any()) :: :ignore | {:error, any()} | {:ok, pid()}
  def start_link(opts) do
    sentiment_words = Keyword.fetch!(opts, :sentiment_words)
    cleaners = Keyword.fetch!(opts, :cleaners)

    GenStage.start_link(__MODULE__, {sentiment_words, cleaners})
  end

  def init(initial_state) do
    {:consumer, initial_state,
     subscribe_to:
       Enum.map(elem(initial_state, 1), fn cleaner ->
         {cleaner, min_demand: 1, max_demand: 1000}
       end)}
  end

  def handle_events(events, _from, {sentiment_words, cleaners}) do
    sentiments =
      Enum.filter(events, fn event ->
        Enum.any?(sentiment_words, fn a -> a in event end)
      end)
    |> Enum.map(fn valid_event->
          Enum.join(valid_event, " ") |> get_score()
    end)

    if not Enum.empty?(sentiments), do: IO.inspect sentiments
    {:noreply, [], {sentiment_words, cleaners}}
  end

  def get_score(string) do
    case post_with_retry(string, @sentiment_retries) do
      {:ok, %{"label" => _label, "score" => _score} = body} ->
        normalized_sentiment(body)

      {:error, reason} ->
        Logger.warning("Sentiment service unavailable: #{inspect(reason)}")
        0.0
    end
  end

  defp post_with_retry(_string, 0), do: {:error, :max_retries}

  defp post_with_retry(string, attempts_left) do
    case Req.post(@sentiment_url, json: %{text: string}) do
      {:ok, %Req.Response{body: body}} ->
        {:ok, body}

      {:error, reason} ->
        Process.sleep(@sentiment_retry_ms)
        post_with_retry(string, attempts_left - 1)
    end
  end

  def normalized_sentiment(%{"label" => label, "score" => score}) do
    case String.upcase(label) do
      "POSITIVE" -> score
      "NEGATIVE" -> -score
      "NEUTRAL" -> 0
    end
  end
end
