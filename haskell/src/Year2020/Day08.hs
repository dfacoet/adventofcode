module Year2020.Day08 (part1, part2) where

import Data.List (inits, tails)
import Data.List.Split (splitOn)
import qualified Data.Set (Set, empty, insert, member)

part1 :: String -> String
part1 = show . fst . findLoop . parseInput

part2 :: String -> String
part2 s = show . fst . head . filter (not . snd) $ map findLoop (candidatePrograms (parseInput s))

data InstructionT = Acc | Jmp | Nop deriving (Show)

type Instruction = (InstructionT, Int)

parseInput :: String -> [Instruction]
parseInput = map parseInstruction . lines

parseInstruction :: String -> Instruction
parseInstruction s = (i, readSigned n)
  where
    (istr, n) = case splitOn " " s of
      [istr', n'] -> (istr', n')
      _ -> error ("Invalid instruction tuple: " ++ s)
    i = case istr of
      "acc" -> Acc
      "jmp" -> Jmp
      "nop" -> Nop
      _ -> error ("Invalid instruction: " ++ s)

readSigned :: String -> Int
readSigned s = case s of
  '+' : ss -> read ss
  ss -> read ss

findLoop :: [Instruction] -> (Int, Bool)
findLoop = execute 0 0 Data.Set.empty

execute :: Int -> Int -> Data.Set.Set Int -> [Instruction] -> (Int, Bool)
execute acc idx cache is
  | Data.Set.member idx cache = (acc, True)
  | nidx >= length is = (acc, False)
  | otherwise = execute nacc nidx (Data.Set.insert idx cache) is
  where
    (nacc, nidx) =
      case is !! idx of
        (Acc, n) -> (acc + n, idx + 1)
        (Jmp, n) -> (acc, idx + n)
        (Nop, _) -> (acc, idx + 1)

candidatePrograms :: [Instruction] -> [[Instruction]]
candidatePrograms is = map replaceInstruction (splits is)
  where
    replaceInstruction :: ([Instruction], [Instruction]) -> [Instruction]
    replaceInstruction (xs, y : ys) = xs ++ swap y : ys
    replaceInstruction (xs, _) = xs

swap :: Instruction -> Instruction
swap (i, n) = (i', n)
  where
    i' = case i of
      Acc -> Acc
      Jmp -> Nop
      Nop -> Jmp

splits :: [a] -> [([a], [a])]
splits xs = zip (inits xs) (tails xs)
