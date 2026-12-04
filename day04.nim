import std/[strutils, sequtils, tables, algorithm, sugar, math, options, strformat]

proc barcodeIntersect(barcodes: seq[string]): Option[string] =
  assert len(barcodes) > 0
  var barcode = barcodes[0]
  let n = len(barcode)
  for i in 1..<len(barcodes):
    let barcodeItem = barcodes[i]
    for k in 0..<len(barcodeItem):
      if barcodeItem[k] != '?':
        if barcode[k] == '?':
          barcode[k] = barcodeItem[k]
        elif barcode[k] != barcodeItem[k]:
          return none(string)
  return some(barcode)

proc guessProgramWithSize(barcode: string, n: int): Option[string] =
  let iters = (len(barcode) + n - 1) div n
  var barcodeChunks = newSeq[string]()
  for i in 0..<iters:
    barcodeChunks.add(barcode.substr(i*n, min((i+1)*n - 1, len(barcode))))
  return barcodeIntersect(barcodeChunks)

proc guessProgram(barcode: string): string =
  for n in 1..len(barcode):
    let program = guessProgramWithSize(barcode, n)
    if program.isSome:
      return program.get()
  return "" # unreachable

echo lines("day04.txt").toSeq().map(guessProgram).map(p => len(p)).foldl(a + b)
echo len(guessProgram(lines("day04.txt").toSeq().join()))
