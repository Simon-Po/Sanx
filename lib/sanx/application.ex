defmodule Sanx.Application do
  use Application

  def start(_type, args) do
    words = Keyword.fetch!(args, :sentiment_words)

    analysts =
      words
      |> Enum.with_index()
      |> Enum.map(fn {sentiment_word_list, index} ->
        Supervisor.child_spec(
          {Sanx.SentimentAnalyst,
           [
             sentiment_words: sentiment_word_list,
             pipeline_id: index,
             start_service: index == 0
           ]},
          id: {:sentiment_analyst, index}
        )
      end)

    Supervisor.start_link(analysts, strategy: :one_for_one)
  end
end
