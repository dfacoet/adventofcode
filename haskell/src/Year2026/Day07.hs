module Year2026.Day07 (part1, part2) where

import Control.Applicative (asum)
import Data.List.Split (splitOn)
import qualified Data.Map as Map
import qualified Data.Maybe as Maybe

part1 :: String -> String
part1 = show . find "SHOVEL" . parseInput

part2 :: String -> String
part2 = show . find "X" . parseInput

-- ({name: coeff}, b) represents sum(coeff*name) = b
type Equation = (Map.Map String Integer, (Integer, Integer))

parseInput :: String -> [Equation]
parseInput = map parseLine . lines

parseLine :: String -> Equation
parseLine s = case splitOn " " s of
  [name, "is", "at", c] -> (Map.singleton name 1, readTuple c)
  [name, "is", d, "from", other] -> (Map.fromList [(name, 1), (other, -1)], readTuple d)
  [name, "is", "between", a, "and", b] -> (Map.fromList [(name, 2), (a, -1), (b, -1)], (0, 0))
  _ -> error "invalid input"

readTuple :: (Read a) => String -> (a, a)
readTuple s = case splitOn "," s of
  [x, y] -> (readSigned x, readSigned y)
  _ -> error "invalid input"
  where
    readSigned = read . filter (/= '+')

find :: String -> [Equation] -> (Integer, Integer)
find name eqs = Maybe.fromMaybe (find name newEqs) (findSingle name eqs)
  where
    pivot = head eqs
    y = head $ filter (/= name) (Map.keys $ fst pivot)
    newEqs = Maybe.mapMaybe (eliminate y pivot) (tail eqs)

findSingle :: String -> [Equation] -> Maybe (Integer, Integer)
findSingle name =
  asum
    . map
      ( \(as, (bx, by)) -> case Map.toList as of
          [(n, a)] | n == name -> Just (bx `div` a, by `div` a)
          _ -> Nothing
      )

eliminate :: String -> Equation -> Equation -> Maybe Equation
eliminate name (cPivot, (bxPivot, byPivot)) (cs, (bx, by)) = case Map.lookup name cPivot of
  Just cy -> case Map.lookup name cs of
    Just cy' ->
      let g = gcd cy cy'
          a = div cy g
          a' = div cy' g
          newCs = Map.filter (/= 0) $ Map.unionWith (+) (Map.map (* a) cs) (Map.map (* (-a')) cPivot)
          newB = (a * bx - a' * bxPivot, a * by - a' * byPivot)
       in if Map.null newCs
            then Nothing -- assumes no contradiction - need to check newB = (0, 0)
            else Just (newCs, newB)
    Nothing -> Just (cs, (bx, by))
  Nothing -> Nothing
