{-# LANGUAGE LambdaCase #-}

module Year2020.Day11 (part1, part2) where

import qualified Data.Set

part1 :: String -> String
part1 s =
  show $
    (length . snd) $ -- number of occupied in the steady state
      converge step (parseInputOne s)

part2 :: String -> String
part2 s = (show . countOccupied) $ converge stepTwo $ parseInputTwo s

converge :: ((a, Int) -> (a, Int)) -> a -> a
converge f initial = fst . head . filter ((== 0) . snd) $ iterate f (initial, -1)

type Seats = (Data.Set.Set (Int, Int), Data.Set.Set (Int, Int)) -- (free, occupied)

parseInputOne :: String -> Seats
parseInputOne s =
  foldl
    ( \acc (i, jrow) ->
        acc
          <> foldl
            ( \(f, o) (j, c) -> case c of
                'L' -> (Data.Set.insert (i, j) f, o)
                '#' -> (f, Data.Set.insert (i, j) o)
                '.' -> (f, o)
                _ -> error "Invalid input"
            )
            (Data.Set.empty, Data.Set.empty)
            jrow
    )
    (Data.Set.empty, Data.Set.empty)
    (zip [0 ..] (map (zip [0 ..]) (lines s)))

-- Returns new state and number of changes. Takes the same type to allow easy iteration
-- probably cleaner as a monad
step :: (Seats, Int) -> (Seats, Int)
step ((free, occupied), _) = (freeTo <> occupiedTo, nChanged)
  where
    f :: Int -> Seats -> (Int, Int) -> Seats
    f n (a, b) coord =
      if length (Data.Set.intersection (neighbors coord) occupied) >= n
        then (Data.Set.insert coord a, b)
        else (a, Data.Set.insert coord b)
    subStep :: Int -> Data.Set.Set (Int, Int) -> Seats
    subStep n = foldl (f n) (Data.Set.empty, Data.Set.empty)
    freeTo = subStep 1 free
    occupiedTo = subStep 4 occupied
    nChanged = length (snd freeTo) + length (fst occupiedTo)

neighbors :: (Int, Int) -> Data.Set.Set (Int, Int)
neighbors (x, y) = Data.Set.fromList [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1), (x - 1, y - 1), (x - 1, y + 1), (x + 1, y - 1), (x + 1, y + 1)]

data SeatState = Free | Occupied | NoSeat deriving (Eq, Show)

type Grid = [[SeatState]]

parseInputTwo :: String -> Grid
parseInputTwo s =
  map
    ( map
        ( \case
            '.' -> NoSeat
            'L' -> Free
            '#' -> Occupied
            _ -> error "Invalid input"
        )
    )
    (lines s)

firstOccupied :: [SeatState] -> Bool
firstOccupied [] = False
firstOccupied (x : xs) = case x of
  Occupied -> True
  Free -> False
  NoSeat -> firstOccupied xs

stepTwo :: (Grid, Int) -> (Grid, Int)
stepTwo (grid, _) =
  foldl
    ( \(acc, c) irow ->
        let (nrow, d) = stepTwoRow irow
         in (acc ++ [nrow], c + d)
    )
    ([], 0)
    (zip [0 ..] grid)
  where
    xmax = length grid
    ymax = length $ head grid

    occupiedNeighborsTwo :: (Int, Int) -> Int
    occupiedNeighborsTwo (x, y) =
      sum
        ( map
            (fromEnum . firstOccupied)
            [ [(grid !! x) !! y' | y' <- [y + 1 .. ymax - 1]], -- right
              [(grid !! x) !! y' | y' <- reverse [0 .. y - 1]], -- left
              [(grid !! x') !! y | x' <- [x + 1 .. xmax - 1]], -- down
              [(grid !! x') !! y | x' <- reverse [0 .. x - 1]], -- up
              [(grid !! (x + i)) !! (y + i) | i <- [1 .. min (xmax - 1 - x) (ymax - 1 - y)]], -- down-right
              [(grid !! (x + i)) !! (y - i) | i <- [1 .. min (xmax - 1 - x) y]], -- down-left
              [(grid !! (x - i)) !! (y + i) | i <- [1 .. min x (ymax - 1 - y)]], -- up-right
              [(grid !! (x - i)) !! (y - i) | i <- [1 .. min x y]] -- up-left
            ]
        )

    stepTwoRow :: (Int, [SeatState]) -> ([SeatState], Int)
    stepTwoRow (i, row) =
      foldl
        ( \(acc, c) (j, s) ->
            let (ns, d) = case s of
                  Free | occupiedNeighborsTwo (i, j) == 0 -> (Occupied, 1)
                  Occupied | occupiedNeighborsTwo (i, j) >= 5 -> (Free, 1)
                  e -> (e, 0)
             in (acc ++ [ns], c + d)
        )
        ([], 0)
        (zip [0 ..] row)

countOccupied :: Grid -> Int
countOccupied grid = sum [length (filter (== Occupied) row) | row <- grid]
