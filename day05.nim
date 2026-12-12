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

proc appendNum(val: int, a: int, overflow: bool): int =
  if overflow and val >= 1000:
    return val
  else:
    return val * 10 + a

proc multNum(val: int, a: int, overflow: bool): int =
  if overflow and val * a >= 10000:
    return val
  else:
    return val * a

proc substitute(val: int, a: int, b: int): int =
  var v = val
  var newVal = 0
  var i = 0
  if val == 0 and a == 0:
    return b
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
assert substitute(10, 1, 9) == 90
assert substitute(10, 0, 9) == 19
assert substitute(0, 0, 9) == 9

proc decToOct(val: int, overflow: bool): int =
  var v = val
  var octVal = 0
  var i = 0
  while v > 0:
    octVal += (10 ^ i) * (v mod 8)
    v = v div 8
    i += 1
  if overflow and octVal >= 10000:
    return val
  else:
    return octVal

assert decToOct(123, false) == 173
assert decToOct(173, false) == 255

proc runOnce(curVal: int, inst: Inst, overflow: bool): int =
  var val = curVal
  case inst.kind:
  of ikNum:
    val = appendNum(val, inst.val, overflow)
  of ikMul:
    val = multNum(val, inst.val, overflow)
  of ikDiv:
    val = val div inst.val
  of ikSubst:
    val = substitute(val, inst.fromVal, inst.toVal)
  of ikOct:
    val = decToOct(val, overflow)
  of ikBksp:
    val = val div 10
  of ikInvalid:
    discard
  return val

proc runProgram(program: seq[Inst], overflow: bool): int =
  var curVal: int = 0
  for inst in program:
    curVal = runOnce(curVal, inst, overflow)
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

echo uniqueValues(allThreeLengthPrograms(availableInst).map(p => runProgram(p, false))).foldl(a + b)

proc evalAllPossiblePrograms(instList: seq[Inst]): seq[int] =
  var values = toHashSet[int]([0])
  while true:
    let prevValues = values
    for value in prevValues:
      for inst in instList:
        values.incl(runOnce(value, inst, true))
    if len(prevValues) == len(values):
      return values.toSeq()

echo evalAllPossiblePrograms(availableInst).foldl(a + b)
