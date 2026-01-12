#!/usr/bin/env python3

from fastapi import FastAPI
from pydantic import BaseModel
from transformers import pipeline
import uvicorn

classifier = pipeline(
    "sentiment-analysis",
    model="cardiffnlp/twitter-roberta-base-sentiment-latest"
)

app = FastAPI(title="Local Sentiment Service")

class SentimentRequest(BaseModel):
    text: str

class SentimentResponse(BaseModel):
    label: str
    score: float

@app.post("/sentiment", response_model=SentimentResponse)
def analyze_sentiment(req: SentimentRequest):
    result = classifier(req.text)[0]
    return {
        "label": result["label"],
        "score": result["score"]
    }

if __name__ == "__main__":
    uvicorn.run(
        "sentiment_server:app",
        host="127.0.0.1",
        port=8000,
        reload=False
    )
