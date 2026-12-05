module Year2020.Day10 (part1, part2) where

import Data.List (sort)
import qualified Data.Map
import Lib.Counter (Counter, count)

part1 :: String -> String
part1 = show . onesTimesThrees . count . diffs . allJoltages . parseInput

part2 :: String -> String
part2 = show . product . map (tribonacci . (+ 1)) . consecutiveOnes . diffs . allJoltages . parseInput

parseInput :: String -> [Int]
parseInput = map read . lines

allJoltages :: [Int] -> [Int]
allJoltages xs = 0 : s ++ [last s + 3]
  where
    s = sort xs

diffs :: [Int] -> [Int]
diffs xs = zipWith (-) (tail xs) xs

onesTimesThrees :: Counter Int Int -> Int
onesTimesThrees c = Data.Map.findWithDefault 0 1 c * Data.Map.findWithDefault 0 3 c

-- Differences are all 1 or 3. Adaptors with a difference of 3 cannot be removed,
-- so deal with each sequence of one independently. Removing an endpoint correspond
-- to "grouping" its two gaps into one. The gaps obtained by removing endpoints in
-- a sequence of N ones correspond to the number of partitions of N; only summands
-- <=3 are allowed. The number of such partitions is tribonacci N+1.
-- Proof by induction: partitions for N+3 are obtained by prepending a 3 to each
-- partition of N, a 2 to each partition on N+1, a 1 to each partition of N+2.
consecutiveOnes :: [Int] -> [Int]
consecutiveOnes xs =
  fst $
    foldl
      ( \(acc, c) x -> case x of
          1 -> (acc, c + 1)
          3 -> if c > 0 then (acc ++ [c], 0) else (acc, c)
          _ -> error "Only ones and threes"
      )
      ([], 0)
      xs

tribonacci :: Int -> Int
tribonacci 0 = 0
tribonacci 1 = 1
tribonacci 2 = 1
tribonacci n = tribonacci (n - 3) + tribonacci (n - 2) + tribonacci (n - 1)
