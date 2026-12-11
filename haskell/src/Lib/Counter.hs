module Lib.Counter (Counter, count, getN, mostCommon) where

import qualified Data.List
import qualified Data.Map
import qualified Data.Maybe

type Counter k v = Data.Map.Map k v

count :: (Ord k, Num v) => [k] -> Counter k v
count = foldl (\acc key -> Data.Map.insertWith (+) key 1 acc) Data.Map.empty

mostCommon :: Ord v => Counter k v -> [k]
mostCommon = map fst . Data.List.sortOn snd . Data.Map.toList

getN :: (Ord k, Num v) => k -> Counter k v -> v
getN k counter = Data.Maybe.fromMaybe 0 (Data.Map.lookup k counter)
