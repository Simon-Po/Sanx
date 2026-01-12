# TODO 


- [x] right now i switched to a new model in the python sentiment server, it works but it gives back "negative", "positive" and "neutral"
    I should map these to sentiment values but for that i would also need to the probability that it is correct.

- [ ] TODO:<1>: Currently deciding manually how many cleaner processes are needed this could be a dynamic supervisor.
                For this usecase it would make sense to make a registry for every pipeline which every service can look up there preceedings steps in
- [x] TODO:<2>: In elixir only one Application can be started from a mix.exs file which means the logic which is in 
```
    +---------------------+
    |     Application     |
    |  (Sanx.Application) |
    +----------+----------+
           |
           |
   +-------+------------------+
   |                          |
+--+----------------+  +------+----------------+
| SentimentAnalyzer |  | SentimentAnalyzer     |
| Supervisor (1)    |  | Supervisor (2)        |
| port: 8000        |  | port: 8001            |
| words: ["us"]     |  | words: ["trump"]      |
+-------------------+  +-----------------------+
           |                          |
           |                          |
   +-------+------+           +-------+------+
   |   Worker(s)  |           |   Worker(s)  |
   |   / GenServer|           |   / GenServer|
   +--------------+           +--------------+

```

