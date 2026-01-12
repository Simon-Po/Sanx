defmodule Sanx.SentimentAnalyst do
  use Supervisor

  def start_link(args) do
    Supervisor.start_link(__MODULE__, args)
  end

  @sentiment_service_port 8000

  @impl true
  def init(args) do
    url =
      Keyword.get(
        args,
        :url,
        "wss://jetstream2.us-east.bsky.network/subscribe?wantedCollections=app.bsky.feed.post"
      )

    sentiment_words = Keyword.fetch!(args, :sentiment_words)
    pipeline_id = Keyword.fetch!(args, :pipeline_id)
    start_service? = Keyword.get(args, :start_service, true)
    handler_name = :"sanx_data_handler_#{pipeline_id}"

    cleaners =
      for n <- 1..3 do
        :"sanx_data_cleaner_#{pipeline_id}_#{n}"
      end

    ws_client_name = :"sanx_ws_client_#{pipeline_id}"

    sentiment_service_child =
      if start_service? do
        [
          Supervisor.child_spec(
            {Sanx.SentimentServer, [port: @sentiment_service_port]},
            restart: :temporary
          )
        ]
      else
        []
      end

    children =
      sentiment_service_child ++
        [
          Supervisor.child_spec(
            {Sanx.DataHandler, name: handler_name},
            id: {:data_handler, pipeline_id}
          ),

          # TODO:<1> -> Could be a dynamic supervisor
          Supervisor.child_spec(
            {Sanx.DataCleaner, name: Enum.at(cleaners, 0), handler: handler_name},
            id: {:data_cleaner_1, pipeline_id}
          ),
          Supervisor.child_spec(
            {Sanx.DataCleaner, name: Enum.at(cleaners, 1), handler: handler_name},
            id: {:data_cleaner_2, pipeline_id}
          ),
          Supervisor.child_spec(
            {Sanx.DataCleaner, name: Enum.at(cleaners, 2), handler: handler_name},
            id: {:data_cleaner_3, pipeline_id}
          ),
          {Sanx.DataConsumerPrinter, [sentiment_words: sentiment_words, cleaners: cleaners]},
          # {Sanx.DataConsumerDb, [sentiment_words: sentiment_words, cleaners: cleaners]},
          {Sanx.WsClient, [url: url, state: nil, handler: handler_name, name: ws_client_name]}
        ]

    Supervisor.init(children, strategy: :one_for_one)
  end
end
