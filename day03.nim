import std/[strutils, sequtils, tables, algorithm, sugar, assertions, strformat]

type
  Grid = object
    data: seq[bool]
    N: int

proc newGrid(lines: seq[string]): Grid =
  let N = cast[int](len(lines[0]))
  var grid = Grid(data: newSeq[bool](N * N), N: N)
  for y in 0..<N:
    let line = lines[y]
    for x in 0..<N:
      let c = line[x]
      grid.data[y * N + x] = if c == '.': false else: true
  return grid

var grid = newGrid(lines("day03.txt").toSeq())

proc `[]`(grid: Grid, x, y: int): bool =
  assert(x >= 0 and y >= 0 and x < grid.N and y < grid.N, &"x={x}, y={y}, N={grid.N}")
  return grid.data[y * grid.N + x]

proc squares(grid: Grid): int =
  result = 0
  for N in 2..grid.N:
    for i in 0..(grid.N - N):
      for j in 0..(grid.N - N):
        result += cast[int](grid[i, j] and grid[i + N - 1, j] and grid[i, j + N - 1] and grid[i + N - 1, j + N - 1])

proc rotatedSquares(grid: Grid): int =
  result = 0
  for N in 2..grid.N:
    for i in 0..(grid.N - N):
      for j in 0..(grid.N - N):
        for k in 0..<N-1:
          result += cast[int](grid[i + k, j] and grid[i + N - 1 - k, j + N - 1] and grid[i, j + N - 1 - k] and grid[i + N - 1, j + k])

echo squares(grid)
echo rotatedSquares(grid)
