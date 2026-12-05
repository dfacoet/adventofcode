module Year2026.Day02 (part1, part2) where

import qualified Data.Map
import Data.Maybe (fromJust)

part1 :: String -> String
part1 s = show . snd $ foldl (\(current, c) target -> (target, c + dist current target)) ('r', 0) (parseInput s)

part2 :: String -> String
part2 = show . maxDist . parseInput

parseInput :: String -> String
parseInput = head . lines

colors :: String
colors = "roygbv"

distMap :: Data.Map.Map Char (Data.Map.Map Char Int)
distMap =
  foldl
    ( \m1 (i, c1) ->
        Data.Map.insert
          c1
          ( foldl
              (\m2 (j, c2) -> Data.Map.insert c2 (1 + ((j - i - 1) `mod` 6)) m2)
              Data.Map.empty
              (zip [0 ..] colors)
          )
          m1
    )
    Data.Map.empty
    (zip [0 ..] colors)

dist :: Char -> Char -> Int
dist c1 c2 = fromJust $ Data.Map.lookup c2 $ fromJust $ Data.Map.lookup c1 distMap

maxDist :: String -> Int
-- The optimal strategy is to sort the program in "rvbgyo" order (stay on the same color if possible, if not go
-- to the next furthest). Staying on the same color adds 6, moving to next color adds 5=(6-1), if a color is
-- missing, skipping to the next adds 4=(6-1-1) etc, i.e. missing colors don't matter as long as there's at least one 'o'.
maxDist s =
  if 'o' `elem` s
    then 6 * length s - 5
    else error "Not supported"
