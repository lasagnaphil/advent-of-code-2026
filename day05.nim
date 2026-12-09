import std/[strutils, strformat, sequtils, tables, algorithm, sugar, math, sets, assertions]

type
  InstKind = enum
    ikInvalid,
    ikNum,
    ikMul,
    ikDiv,
    ikSubst,
    ikOct,
    ikBksp

  Inst = object
    case kind: InstKind
    of ikNum, ikMul, ikDiv:
      val: int8
    of ikSubst:
      fromVal, toVal: int8
    of ikOct, ikBksp, ikInvalid:
      discard

proc numDigits(val: int): int =
  var v = val
  var digits: int = 0
  while v >= 10:
    digits += 1
    v = v div 10
  return digits

proc substitute(val: int, a: int, b: int): int =
  var v = val
  var newVal = 0
  var i = 0
  while v > 0:
    let digit = v mod 10
    if digit == a:
      newVal += (10 ^ i) * b
    else:
      newVal += (10 ^ i) * digit
    v = v div 10
    i += 1
  return newVal

assert substitute(81, 1, 9) == 89

proc decToOct(val: int): int =
  var v = val
  var octVal = 0
  var i = 0
  while v > 0:
    octVal += (10 ^ i) * (v mod 8)
    v = v div 8
    i += 1
  return octVal

assert decToOct(123) == 173
assert decToOct(173) == 255

proc run(program: seq[Inst]): int =
  var curVal: int = 0
  for inst in program:
    case inst.kind:
    of ikNum:
      curVal = curVal * 10 + inst.val
    of ikMul:
      curVal *= inst.val
    of ikDiv:
      curVal = curVal div inst.val
    of ikSubst:
      curVal = substitute(curVal, inst.fromVal, inst.toVal)
    of ikOct:
      curVal = decToOct(curVal)
    of ikBksp:
      curVal = curVal div 10
    of ikInvalid:
      discard
  return curVal

proc isDigit(c: char): bool =
  return c >= '0' and c <= '9'

proc digitToInt(c: char): int8 =
  return cast[int8](c) - cast[int8]('0')

proc parseToken(token: string): Inst =
  if isDigit(token[1]):
    if token[2] == '-':
      return Inst(kind: ikSubst, fromVal: digitToInt(token[1]), toVal: digitToInt(token[4]))
    else:
      return Inst(kind: ikNum, val: digitToInt(token[1]))
  else:
    case token[1]:
    of '*':
      return Inst(kind: ikMul, val: digitToInt(token[2]))
    of '/':
      return Inst(kind: ikDiv, val: digitToInt(token[2]))
    of 'o':
      return Inst(kind: ikOct)
    of 'b':
      return Inst(kind: ikBksp)
    else:
      return Inst(kind: ikInvalid)

proc instToToken(inst: Inst): string =
  case inst.kind:
  of ikNum:
    return &"[{inst.val}]"
  of ikMul:
    return &"[*{inst.val}]"
  of ikDiv:
    return &"[/{inst.val}]"
  of ikSubst:
    return &"[{inst.fromVal}->{inst.toVal}]"
  of ikOct:
    return "[oct]"
  of ikBksp:
    return "[bksp]"
  of ikInvalid:
    return "[invalid]"

proc allThreeLengthPrograms(instList: seq[Inst]): seq[seq[Inst]] =
  var programs = newSeq[seq[Inst]]()
  for instA in instList:
    for instB in instList:
      for instC in instList:
        programs.add(@[instA, instB, instC])
  return programs

proc uniqueValues[T](values: seq[T]): seq[T] =
  return toHashSet(values).toSeq()

# let availableInst = "[9] [*9] [/2] [1->9] [oct] [bksp]".split(' ').map(parseToken)
let availableInst = lines("day05.txt").toSeq()[0].split(' ').map(parseToken)

# echo uniqueValues(allThreeLengthPrograms(availableInst).map(run)).sorted()
# echo uniqueValues(allThreeLengthPrograms(availableInst).map(run)).foldl(a + b)

for (program, result) in allThreeLengthPrograms(availableInst).map(program => (program, run(program))):
  if result != 0:
    echo program.map(instToToken).join(" "), " => ", result
