module Year2020.Day07 (part1, part2) where

import Data.List.Split (splitOn)
import Data.Map (Map, assocs, empty, fromList, insertWith, lookup)
import Data.Maybe (fromJust, fromMaybe, mapMaybe)
import Data.Set (Set, deleteFindMin, empty, fromList, insert, null, singleton, union)

part1 :: String -> String
part1 = show . countContainers startingBag . getContainedRules . parseInput

part2 :: String -> String
part2 s = show $ countBags (parseInput s) startingBag - 1

-- map keys need Ord
data Bag = Bag {adj :: String, color :: String} deriving (Eq, Ord, Show)

data Content = Content {bag :: Bag, nbags :: Int} deriving (Show)

type Rules = Map Bag [Content]

type ContainRules = Map Bag (Data.Set.Set Bag)

startingBag :: Bag
startingBag = (Bag {adj = "shiny", color = "gold"})

parseInput :: String -> Rules
parseInput = Data.Map.fromList . map parseLine . lines

parseLine :: String -> (Bag, [Content])
parseLine s = case splitOnMax 4 ' ' s of
  [t, col, "bags", "contain", rest] ->
    ( Bag {adj = t, color = col},
      mapMaybe parseContent (splitOn ", " rest)
    )
  _ -> error ("Invalid string: " ++ s)

splitOnMax :: Eq a => Int -> a -> [a] -> [[a]]
splitOnMax 0 _ xs = [xs]
splitOnMax n del xs = f : splitOnMax (n - 1) del (drop 1 s)
  where
    (f, s) = break (del ==) xs

parseContent :: String -> Maybe Content
parseContent s = case splitOn " " s of
  "no" : _ -> Nothing
  n : t : col : _ -> Just Content {bag = Bag {adj = t, color = col}, nbags = read n}
  _ -> error ("Invalid string: " ++ s)

-- Fold over DAG instead of recursion?
countBags :: Rules -> Bag -> Int
countBags rules b =
  1
    + sum
      ( map
          (\c -> nbags c * countBags rules (bag c))
          (fromJust $ Data.Map.lookup b rules)
      )

getContainedRules :: Rules -> ContainRules
getContainedRules rules = foldl updateSet Data.Map.empty (assocs rules)
  where
    updateSet :: ContainRules -> (Bag, [Content]) -> ContainRules
    updateSet current (container, contents) =
      foldl
        (\acc cont -> insertWith union (bag cont) (Data.Set.fromList [container]) acc)
        current
        contents

countContainers :: Bag -> ContainRules -> Int
countContainers b rules = length (getContainers rules (Data.Set.singleton b) Data.Set.empty) - 1

getContainers :: ContainRules -> Set Bag -> Set Bag -> Set Bag
getContainers _ emptyQ visited | Data.Set.null emptyQ = visited
getContainers rules queue visited = getContainers rules newQueue newVisited
  where
    (nextBag, nq) = deleteFindMin queue
    newVisited = Data.Set.insert nextBag visited
    newQueue =
      Data.Set.union nq $
        Data.Maybe.fromMaybe Data.Set.empty $ -- if Nothing, found terminal node (not contained by others)
          Data.Map.lookup nextBag rules
