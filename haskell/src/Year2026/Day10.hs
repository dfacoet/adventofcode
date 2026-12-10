module Year2026.Day10 (part1, part2) where

import qualified Data.List.Split as Split
import qualified Data.Map as Map
import qualified Data.Maybe as Maybe
import qualified Data.Set as Set
import Lib.Parsing (readGrid)

part1 :: String -> String
part1 = show . product . map solveGrid . parseInput

part2 :: String -> String
part2 = show . map solveBroadcast . parseInput

type Grid = Map.Map Char (Set.Set (Int, Int))

parseInput :: String -> [Grid]
parseInput s = map parseGrid (Split.splitOn "\n\n" s)

parseGrid :: String -> Grid
parseGrid s = foldl (\acc (i, j, c) -> Map.insertWith Set.union c (Set.singleton (i, j)) acc) Map.empty (readGrid s)

search :: Set.Set (Int, Int) -> Set.Set (Int, Int) -> Int -> Set.Set (Int, Int) -> Set.Set (Int, Int) -> Int
search paths shelters d visited frontier
  | Set.null frontier = error ("No path found after " ++ show d ++ " steps, visited: " ++ show visited)
  | otherwise =
      let nextStep = Set.fold Set.union Set.empty $ Set.map neighbors frontier
          found = not . Set.null $ Set.intersection nextStep shelters
          newFrontier = Set.difference (Set.intersection paths nextStep) visited
          newVisited = Set.union visited newFrontier
       in if found then d + 1 else search paths shelters (d + 1) newVisited newFrontier

neighbors :: (Int, Int) -> Set.Set (Int, Int)
neighbors (i, j) = Set.fromList [(i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)]

solveGrid :: Grid -> Int
solveGrid grid = sum $ map (search paths shelters 0 Set.empty . Set.singleton) robots
  where
    paths = Maybe.fromJust $ Map.lookup '.' grid
    shelters = Maybe.fromJust $ Map.lookup 'S' grid
    robots = Set.toList $ Maybe.fromJust $ Map.lookup '@' grid

type Robots = [(Int, Int)]

searchBroadcast' :: Set.Set (Int, Int) -> Set.Set (Int, Int) -> Int -> Set.Set Robots -> Set.Set Robots -> Int
searchBroadcast' allowed shelters d visited frontier
  | Set.null frontier = error ("Solution not found after " ++ show d ++ "\n" ++ show (length visited) ++ " tried: " ++ show visited)
  | otherwise =
      let moves = Set.fold Set.union Set.empty $ Set.map (broadcastMoves allowed) frontier -- todo: compute the union once
          newFrontier = Set.difference moves visited
          found = any (all (`Set.member` shelters)) newFrontier
          newVisited = Set.union visited newFrontier
       in if found then d + 1 else searchBroadcast' allowed shelters (d + 1) newVisited newFrontier

searchBroadcast :: Set.Set (Int, Int) -> Set.Set (Int, Int) -> Robots -> Int
searchBroadcast paths shelters robots = searchBroadcast' (foldl1 Set.union [paths, shelters, Set.fromList robots]) shelters 0 Set.empty (Set.singleton robots)

broadcastMoves :: Set.Set (Int, Int) -> Robots -> Set.Set Robots
broadcastMoves allowed robots =
  Set.fromList
    [ map
        ( \current@(i, j) ->
            let proposed = (i + di, j + dj)
             in if Set.member proposed allowed
                  then proposed
                  else current
        )
        robots
    | (di, dj) <- [(1, 0), (-1, 0), (0, 1), (0, -1)]
    ]

solveBroadcast :: Grid -> Int
solveBroadcast grid = searchBroadcast paths shelters robots
  where
    paths = Maybe.fromJust $ Map.lookup '.' grid
    shelters = Maybe.fromJust $ Map.lookup 'S' grid
    robots = Set.toList $ Maybe.fromJust $ Map.lookup '@' grid
