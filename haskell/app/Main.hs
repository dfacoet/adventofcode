module Main (main) where

import qualified Data.Map as Map
import GeneratedSolutions (solutionMap)
import System.Environment (getArgs)
import Text.Printf (printf)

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
