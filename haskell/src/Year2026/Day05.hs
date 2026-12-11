module Year2026.Day05 (part1, part2) where

import Control.Monad (replicateM, (>=>))
import qualified Data.List
import qualified Data.List.Split
import qualified Data.Maybe
import qualified Data.Set
import qualified Lib.List

part1 :: String -> String
part1 =
  show
    . sum
    . Data.Set.fromList
    . map execute
    . replicateM 3 -- cartesian power on lists
    . parseInput

part2 :: String -> String
part2 s = show . sum $ search (step (parseInput s)) Data.Set.empty (Data.Set.singleton 0)

data Instruction = Digit Int | Mul Int | Div Int | Replace Int Int | Oct deriving (Show)

parseInput :: String -> [Instruction]
parseInput =
  map parseInstruction
    . Data.List.Split.splitOn "] ["
    . Data.Maybe.fromJust
    . (Data.List.stripPrefix "[" >=> stripSuffix "]\n")

stripSuffix :: Eq a => [a] -> [a] -> Maybe [a]
stripSuffix p xs = reverse <$> Data.List.stripPrefix (reverse p) (reverse xs)

parseInstruction :: String -> Instruction
parseInstruction s = case s of
  '*' : n -> Mul (read n)
  '/' : n -> Div (read n)
  "oct" -> Oct
  "bksp" -> Div 10
  ss -> case Data.List.Split.splitOn "->" ss of
    [a, b] -> Replace (read a) (read b)
    [n] -> Digit (read n)
    _ -> error "."

type Digits = [Int] -- little endian

toDigits :: Int -> Int -> Digits
toDigits _ 0 = []
toDigits b n = n `mod` b : toDigits b (n `div` b)

fromDigits :: Digits -> Int
fromDigits ds = sum (zipWith (\k d -> 10 ^ k * d) [(0 :: Int) ..] ds)

executeOne :: Instruction -> Int -> Int
executeOne i = case i of
  Digit n -> (+ n) . (* 10)
  Mul n -> (* n)
  Div n -> (`div` n)
  Replace a b -> replace a b
  Oct -> fromDigits . toDigits 8

replace :: Int -> Int -> Int -> Int
replace 0 x 0 = x
replace a b n = (fromDigits . Lib.List.replaceValue a b . toDigits 10) n

execute :: [Instruction] -> Int
execute = foldl (flip executeOne) 0

search :: Ord a => (a -> [a]) -> Data.Set.Set a -> Data.Set.Set a -> Data.Set.Set a
search f visited frontier
  | Data.Set.null frontier = visited
  | otherwise =
      let newFrontier = Data.Set.difference (Data.Set.fromList (concatMap f frontier)) visited
          newVisited = Data.Set.union visited newFrontier
       in search f newVisited newFrontier

step :: [Instruction] -> Int -> [Int]
step is n = filter (< 10000) $ map (`executeOne` n) is
