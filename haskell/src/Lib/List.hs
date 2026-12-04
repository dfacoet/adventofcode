module Lib.List (lastN, takeEveryN) where

lastN :: Int -> [a] -> [a]
-- fold function ignores element; drops 1 from xs for each element.
-- equivalent to drop (length xs - n) xs, but only walks the list once.
lastN n xs = foldl (const . drop 1) xs (drop n xs)

takeEveryN :: Int -> [a] -> [a]
takeEveryN n (x : xs) = x : takeEveryN n (drop (n - 1) xs)
takeEveryN _ [] = []
