module Year2026.Day07 (part1, part2) where

import Data.List.Split (splitOn)
import qualified Data.Map as Map

part1 :: String -> String
part1 = show . findLocation "SHOVEL" . parseInput

part2 :: String -> String
part2 = show . findLocation "X" . parseInput

data Location = Abs (Int, Int) | Rel String (Int, Int) | Between String String deriving (Show)

type Rules = Map.Map String Location

parseInput :: String -> Rules
parseInput = Map.fromList . map parseLine . lines

parseLine :: String -> (String, Location)
parseLine s = case splitOn " " s of
  [name, "is", "at", c] -> (name, Abs (readTuple c))
  [name, "is", d, "from", other] -> (name, Rel other (readTuple d))
  [name, "is", "between", a, "and", b] -> (name, Between a b)
  _ -> error "invalid input"
  where
    readTuple s = case splitOn "," s of
      [x, y] -> (readSigned x, readSigned y)
      _ -> error "invalid input"
    readSigned s = case s of
      ('+' : ss) -> read ss
      s -> read s

findLocation :: String -> Rules -> (Int, Int)
findLocation name rules = case Map.lookup name rules of
  Just (Abs c) -> c
  Just (Rel other d) -> sum2 d (findLocation other rules)
  Just (Between a b) -> mean2 (findLocation a rules) (findLocation b rules)
  Nothing -> error ("Not found: " ++ name)

sum2 :: (Int, Int) -> (Int, Int) -> (Int, Int)
sum2 (a, b) (c, d) = (a + c, b + d)

mean2 :: (Int, Int) -> (Int, Int) -> (Int, Int)
mean2 (a, b) (c, d) = ((a + c) `div` 2, (b + d) `div` 2)
