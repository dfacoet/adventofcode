module Lib.Counter (Counter, count, mostCommon) where

import qualified Data.List
import qualified Data.Map

type Counter k v = Data.Map.Map k v

count :: (Ord k, Num v) => [k] -> Counter k v
count = foldl (\acc key -> Data.Map.insertWith (+) key 1 acc) Data.Map.empty

mostCommon :: Ord v => Counter k v -> [k]
mostCommon = map fst . Data.List.sortOn snd . Data.Map.toList
