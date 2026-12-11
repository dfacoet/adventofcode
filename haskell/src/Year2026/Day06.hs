module Year2026.Day06 (part1, part2) where

import qualified Data.List.Split as Split
import qualified Data.Map as Map
import qualified Data.Maybe as Maybe
import qualified Data.Set as Set

part1 :: String -> String
part1 s = show result
  where
    grid = parseInput s
    corners = getCorners grid
    d = 2 * (iSqrt (length grid) `div` 2)
    result = case Set.toList $ foldl1 Set.intersection $ map (findAtD grid d) corners of
      [c] -> c
      _ -> error "Solution not found"

part2 :: String -> String
part2 s = show $ findCoords grid ref3 2026
  where
    grid = parseInput s
    ref3 = Map.fromList [(1, (47, 30)), (2, (29, 59)), (3, (56, 35))]

type Grid = Map.Map Int [Int]

parseInput :: String -> Grid
parseInput =
  foldl
    ( \g l ->
        let (n, ns) = case Split.splitOn "-" l of
              [n', ns'] -> (read n', map read (Split.splitOn "," ns'))
              _ -> error "Invalid input"
         in foldl (\acc nn -> Map.insertWith (++) nn [n] acc) (Map.insertWith (++) n ns g) ns
    )
    Map.empty
    . lines

findAtD :: Grid -> Int -> Int -> Set.Set Int
findAtD grid d x = findAtD' grid d (Set.singleton x) (Set.singleton x)

findAtD' :: Grid -> Int -> Set.Set Int -> Set.Set Int -> Set.Set Int
findAtD' _ 0 _ xs = xs
findAtD' grid d visited frontier =
  let newFrontier = Set.difference (Set.fromList (concatMap (Maybe.fromJust . (`Map.lookup` grid)) frontier)) visited
      newVisited = Set.union visited newFrontier
   in findAtD' grid (d - 1) newVisited newFrontier

getCorners :: Grid -> [Int]
getCorners = map fst . Map.toList . Map.filter ((== 2) . length)

iSqrt :: Int -> Int
iSqrt = floor . sqrt . fromIntegral

dist :: Grid -> Int -> Int -> Int -- todo: single search multiple targets
dist grid x t = dist' grid t 0 (Set.singleton x) (Set.singleton x)

dist' :: Grid -> Int -> Int -> Set.Set Int -> Set.Set Int -> Int
dist' grid t d visited frontier
  | Set.member t frontier = d
  | otherwise =
      let newFrontier = Set.difference (Set.fromList (concatMap (Maybe.fromJust . (`Map.lookup` grid)) frontier)) visited
          newVisited = Set.union visited newFrontier
       in dist' grid t (d + 1) newVisited newFrontier

coordAtD :: Int -> (Int, Int) -> Set.Set (Int, Int)
coordAtD d (x, y) = Set.fromList $ concat [[(x + dx, y + d - abs dx), (x + dx, y - d + abs dx)] | dx <- [-d .. d]]

findCandidates :: Grid -> Map.Map Int (Int, Int) -> Int -> [(Int, Int)]
findCandidates grid known n =
  Set.toList $
    foldl1 Set.intersection $
      Map.mapWithKey (\t (i, j) -> coordAtD (dist grid n t) (i, j)) known

findCoords :: Grid -> Map.Map Int (Int, Int) -> Int -> (Int, Int)
findCoords grid known n = case findCandidates grid known n of
  [one] -> one
  _ ->
    let (nextKnown, coords) =
          head $
            Maybe.mapMaybe
              ( \(n', _) -> case findCandidates grid known n' of
                  [one] -> Just (n', one)
                  _ -> Nothing
              )
              (filter ((`Map.notMember` known) . fst) $ Map.toList grid)
     in findCoords grid (Map.insert nextKnown coords known) n
