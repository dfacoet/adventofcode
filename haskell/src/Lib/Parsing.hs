module Lib.Parsing (readGrid) where

readGrid :: String -> [(Int, Int, Char)]
readGrid s = [(i, j, c) | (i, row) <- zip [0 ..] (lines s), (j, c) <- zip [0 ..] row]
