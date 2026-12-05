module Year2020.Day12 (part1, part2) where

part1 :: String -> String
part1 s = show . manhattanD . snd $ foldl shipStep (0, (0, 0)) (parseInput s)

part2 :: String -> String
part2 s = show . manhattanD . snd $ foldl step ((10, 1), (0, 0)) (parseInput s)

data Instruction = Vertical Int | Horizontal Int | Turn Int | Forward Int deriving (Show)

parseInput :: String -> [Instruction]
parseInput = map parseLine . lines

parseLine :: String -> Instruction
parseLine s = case s of
  'N' : n -> Vertical (read n)
  'S' : n -> Vertical (-read n)
  'E' : n -> Horizontal (read n)
  'W' : n -> Horizontal (-read n)
  'F' : n -> Forward (read n)
  r
    | r == "L180" || r == "R180" -> Turn 2
    | r == "L270" || r == "R90" -> Turn 3
    | r == "L90" || r == "R270" -> Turn 1
  _ -> error "Invalid instruction"

type ShipState = (Int, (Int, Int))

shipStep :: ShipState -> Instruction -> ShipState
shipStep (d, (x, y)) i = case i of
  Vertical n -> (d, (x, y + n))
  Horizontal n -> (d, (x + n, y))
  Turn n -> ((d + n) `mod` 4, (x, y))
  Forward n ->
    let newI = case d of
          0 -> Horizontal n
          1 -> Vertical n
          2 -> Horizontal (-n)
          3 -> Vertical (-n)
          _ -> error "Invalid state"
     in shipStep (d, (x, y)) newI

manhattanD :: (Int, Int) -> Int
manhattanD (x, y) = abs x + abs y

type State = ((Int, Int), (Int, Int))

step :: State -> Instruction -> State
step ((dx, dy), ship@(x, y)) i = case i of
  Vertical n -> ((dx, dy + n), ship)
  Horizontal n -> ((dx + n, dy), ship)
  Turn 1 -> ((-dy, dx), ship)
  Turn 2 -> ((-dx, -dy), ship)
  Turn 3 -> ((dy, -dx), ship)
  Turn _ -> error "invalid"
  Forward n -> ((dx, dy), (x + n * dx, y + n * dy))
