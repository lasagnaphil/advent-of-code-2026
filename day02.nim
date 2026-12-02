import std/[strutils, sequtils, tables, algorithm, sugar]

let colors = "roygbv"

proc charToInt(c: char): int =
  return case c:
    of 'r': 0
    of 'o': 1
    of 'y': 2
    of 'g': 3
    of 'b': 4
    of 'v': 5
    else: -1

var program = lines("day02.txt").toSeq()[0]

proc run(program: string) =
  var pos = 0
  for inst in program:
    let i = charToInt(inst)
    if pos mod 6 < i:
      pos = (pos div 6) * 6 + i
    else:
      pos = (pos div 6) * 6 + i + 6
  echo pos

proc optimize(program: string): string =
  let table = toCountTable(program)
  result = 'r'.repeat(table['r'])
  for i in countdown(5, 1):
    result &= colors[i].repeat(table[colors[i]])

# part1
run(program)

# part 2
run(optimize(program))
