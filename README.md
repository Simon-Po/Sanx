# Sanx

Elixir GenStage pipeline that streams posts from the public Bluesky Jetstream feed, filters for configured keywords, and scores matching posts with a local sentiment model. Sentiment is requested over HTTP so the model can be swapped for stronger or remote options without changing the Elixir pipeline.

## How it works
- WebSocket client (`Sanx.WsClient`) subscribes to Bluesky Jetstream and forwards raw JSON events.
- Producer (`Sanx.DataHandler`) decodes events, keeps only English posts, and emits raw text.
- Three producer-consumers (`Sanx.DataCleaner`) lowercase text, strip punctuation, and split into tokens.
- Consumers (`Sanx.DataConsumerPrinter` by default) look for configured keywords, when found, they send the text to the sentiment HTTP service and print per-keyword rolling averages.
- Sentiment HTTP service (`Sanx.SentimentServer`) runs a Python FastAPI app using a Hugging Face transformer, because it is only contacted via HTTP, you can replace it with a heavier model or remote endpoint without changing the Elixir code.

## GenStage flow
```
[Bluesky Jetstream WS]
        |
        v
   WsClient (WebSockex)
        |
        v
 DataHandler (producer)
        |
        v
 DataCleaner 1..3 (producer-consumers)
        |
        v
 DataConsumerPrinter / DataConsumerDb (consumers)
        |
        v
 Sentiment HTTP service (Python FastAPI + transformers)
```

## Setup
1) Elixir/Erlang installed (tested with Elixir 1.19) and Python 3.  
2) Install Elixir deps: `mix deps.get`.  
3) Set up the Python sentiment service deps (runs automatically on the first pipeline if port 8000 is free):
   ```bash
   python3 -m venv venv
   source venv/bin/activate
   pip install fastapi "uvicorn[standard]" transformers torch
   ```

## Running
- Default keywords live in `mix.exs` (`sentiment_words: [["trump"]]`). Add more keyword lists to watch multiple pipelines, e.g. `[["trump"], ["economy", "inflation"]]`.
- Start the pipeline: `mix run --no-halt`. The first pipeline will start the local Python service unless something is already listening on port 8000.
- Output shows each matched post with its sentiment score and running average for that keyword group.

## Development notes
- The sentiment server is intentionally isolated behind HTTP so you can drop in a different model or host it elsewhere without touching the GenStage stages.
- `Sanx.DataConsumerDb` is scaffolded for persistence switch the consumer in `Sanx.SentimentAnalyst` if you want to store scores instead of printing.
