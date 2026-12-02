module Year2020.Day15 (part1, part2) where

import Data.List.Split (splitOn)
import qualified Data.Map
import qualified Data.Maybe

part1 :: String -> String
part1 = show . solve 2020 . parseInput

part2 :: String -> String
part2 = show . solve 30000000 . parseInput

parseInput :: String -> [Int]
parseInput = map read . splitOn ","

play :: Int -> [Int] -> (Int, Data.Map.Map Int Int)
play 0 (x : _) = (x, Data.Map.empty)
play turn initial = (n, Data.Map.insert lastN (turn - 1) memory)
  where
    (lastN, memory) = play (turn - 1) initial
    n =
      Data.Maybe.fromMaybe
        ( case Data.Map.lookup lastN memory of
            Just mentionTurn -> turn - 1 - mentionTurn
            Nothing -> 0
        )
        (initial !!? turn)

(!!?) :: [a] -> Int -> Maybe a
xs !!? i
  | i < length xs = Just (xs !! i)
  | otherwise = Nothing

solve :: Int -> [Int] -> Int
solve n = fst . play (n - 1)
