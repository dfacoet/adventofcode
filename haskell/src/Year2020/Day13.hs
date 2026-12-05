module Year2020.Day13 (part1, part2) where

import Data.List.Split (splitOn)
import Lib.Combinations (pairs)
import Text.Read (readMaybe)

part1 :: String -> String
part1 = show . uncurry (*) . uncurry getFirstBus . parseInput

part2 :: String -> String
part2 =
  show
    . crt
    . waitToRemainder
    . snd
    . parseInput

parseInput :: String -> (Int, [(Int, Int)]) -- [(bus n., index in input list)]
parseInput s = case lines s of
  [t, bs] -> (read t, [(a, b) | (Just a, b) <- zip (map readMaybe (splitOn "," bs)) [0 ..]])
  _ -> error "Invalid input"

getFirstBus :: Int -> [(Int, Int)] -> (Int, Int)
getFirstBus t buses = minimum $ map (\(b, _) -> ((-t) `mod` b, b)) buses

waitToRemainder :: [(Int, Int)] -> [(Int, Int)]
waitToRemainder = map (\(a, b) -> (a, if b == 0 then 0 else a - b))

crt :: [(Int, Int)] -> Int
-- Use the Chinese remainder theorem and the extended Euclidean algorithm
-- to compute the smallest integer with the given remainders
crt xs = sum (zipWith3 product3 as mms nns) `mod` prodAll
  where
    ns = map fst xs
    as = map snd xs
    prodAll =
      if any ((> 1) . uncurry gcd) (pairs ns)
        then error "Ni are not coprime"
        else product ns
    nns = map (prodAll `div`) ns
    mms = [m | (_, m, _) <- zipWith eGCD nns ns]

eGCD :: Int -> Int -> (Int, Int, Int)
-- Extended Euclidean algorithm
-- eGCD a b = (g, x, y) such that g=a*x+b*y=gcd a b
eGCD 0 b = (b, 0, 1)
eGCD a b = let (g, s, t) = eGCD (b `mod` a) a in (g, t - (b `div` a) * s, s)

product3 :: Int -> Int -> Int -> Int
product3 a b c = a * b * c
