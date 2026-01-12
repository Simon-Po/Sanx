defmodule T do
  def run do
    [path, todo_path] = System.argv()
    IO.inspect(gather_todos(todo_path))
    find_all_todo_files(path)
  end

  def gather_todos(todo_path) do
    File.read!(todo_path)
    |> String.split("\n")
    |> Enum.with_index(1)
    |> Enum.reduce([], fn {line, line_number}, acc ->
      if String.contains?(line, "TODO:") do
        [[line_number: line_number, content: line] | acc]
      else
        acc
      end
    end)
    |> Enum.reverse()
    |> Enum.map(fn c ->
      Keyword.get_and_update(c,:content,fn content ->
        ln = Keyword.get(c,:line_number)

        {content, String.trim(hd(tl(tl(String.split(content, ":", [parts: 3])))))}

      end)
    end)
  end

  def find_all_todo_files(path) do
    File.ls!(path)
    |> Enum.flat_map(fn entry ->
      full_path = Path.join(path, entry)

      cond do
        entry == "deps" or entry == "_build" or entry == "__pycache__" or entry == ".elixir_ls"  or
            entry == "venv" or entry == "TODO.md" or entry == "todo.exs"->
          []

        File.dir?(full_path) ->
          find_all_todo_files(full_path)

        File.regular?(full_path) ->
          [full_path]

        true ->
          []
      end
    end)
    |> Enum.filter(fn full_path ->
      File.read!(full_path) |> String.contains?("TODO:<")
    end)
  end
end

IO.inspect(T.run())
