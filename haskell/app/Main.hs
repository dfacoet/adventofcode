module Main (main) where

import qualified Data.Map as Map
import GeneratedSolutions (solutionMap)
import System.Environment (getArgs)
import Text.Printf (printf)
<<<<<<< HEAD
=======
import qualified Year2015.Day01
import qualified Year2019.Day01
import qualified Year2019.Day02
import qualified Year2019.Day04
import qualified Year2019.Day08
import qualified Year2020.Day01
import qualified Year2020.Day02
import qualified Year2020.Day03
import qualified Year2020.Day04
import qualified Year2020.Day05
import qualified Year2020.Day06
import qualified Year2020.Day07
import qualified Year2020.Day08
import qualified Year2024.Day01
import qualified Year2024.Day02
import qualified Year2024.Day04
import qualified Year2024.Day07
import qualified Year2024.Day22
import qualified Year2024.Day25
>>>>>>> a3d167f (Haskell 2020-03)

main :: IO ()
main = do
  args <- getArgs
  case args of
    [yearStr, dayStr] -> case (reads yearStr, reads dayStr) of
      ((year, "") : _, (day, "") : _) -> runSolution year day Nothing
      _ -> usageError
    [yearStr, dayStr, "--input", inputPath] -> case (reads yearStr, reads dayStr) of
      ((year, "") : _, (day, "") : _) -> runSolution year day (Just inputPath)
      _ -> usageError
    _ -> usageError

usageError :: IO ()
usageError = putStrLn "Usage: haskell-exe <year> <day> [optional: --input <input_file_path>]"

runSolution :: Integer -> Integer -> Maybe String -> IO ()
runSolution year day path = do
  input <-
    readFile
      ( case path of
          Just p -> p
          Nothing -> printf "input/y%dd%02d.txt" year day
      )
  putStrLn $ printf "year %d day %02d" year day
  putStrLn "================"
  case Map.lookup (year, day) solutionMap of
    Just (part1, part2) -> do
      putStrLn $ "part1: " ++ part1 input
      putStrLn $ "part2: " ++ part2 input
    Nothing -> putStrLn $ printf "No solution found for y%dd%02d" year day
<<<<<<< HEAD
=======

type SolutionFn = String -> String

solutionMap :: Map.Map (Integer, Integer) (SolutionFn, SolutionFn)
solutionMap =
  Map.fromList
    [ ((2015, 01), (Year2015.Day01.part1, Year2015.Day01.part2)),
      ((2019, 01), (Year2019.Day01.part1, Year2019.Day01.part2)),
      ((2019, 02), (Year2019.Day02.part1, Year2019.Day02.part2)),
      ((2019, 04), (Year2019.Day04.part1, Year2019.Day04.part2)),
      ((2019, 08), (Year2019.Day08.part1, Year2019.Day08.part2)),
      ((2020, 01), (Year2020.Day01.part1, Year2020.Day01.part2)),
      ((2020, 02), (Year2020.Day02.part1, Year2020.Day02.part2)),
      ((2020, 03), (Year2020.Day03.part1, Year2020.Day03.part2)),
      ((2020, 04), (Year2020.Day04.part1, Year2020.Day04.part2)),
      ((2020, 05), (Year2020.Day05.part1, Year2020.Day05.part2)),
      ((2020, 06), (Year2020.Day06.part1, Year2020.Day06.part2)),
      ((2020, 07), (Year2020.Day07.part1, Year2020.Day07.part2)),
      ((2020, 08), (Year2020.Day08.part1, Year2020.Day08.part2)),
      ((2024, 01), (Year2024.Day01.part1, Year2024.Day01.part2)),
      ((2024, 02), (Year2024.Day02.part1, Year2024.Day02.part2)),
      ((2024, 04), (Year2024.Day04.part1, Year2024.Day04.part2)),
      ((2024, 07), (Year2024.Day07.part1, Year2024.Day07.part2)),
      ((2024, 22), (Year2024.Day22.part1, Year2024.Day22.part2)),
      ((2024, 25), (Year2024.Day25.part1, Year2024.Day25.part2))
    ]
>>>>>>> a3d167f (Haskell 2020-03)
