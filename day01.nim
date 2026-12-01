import std/[strutils, sequtils, tables, algorithm, sugar]

var table = toCountTable(lines("day01.txt").toSeq().map(s => s.parseInt()))
table.sort(order = SortOrder.Descending)
echo table.keys().toSeq()[0..2].foldl(a * b)
table.sort(order = SortOrder.Ascending)
echo table.keys().toSeq()[0..2].foldl(a * b)
