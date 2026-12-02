module Year2020.Day16 (part1, part2) where

import qualified Data.Bifunctor
import qualified Data.List
import Data.List.Split (splitOn)
import qualified Data.Map

part1 :: String -> String
part1 s = show . sum $ map (errorRate rules) tickets
  where
    (rules, _, tickets) = parseInput s

part2 :: String -> String
part2 s = show $ multiplyDepartures fieldMap ticket
  where
    (rules, ticket, tickets) = parseInput s
    fieldMap = findMatch $ findRuleMap rules ticket tickets

data Rule = Rule {ruleName :: String, r1 :: (Int, Int), r2 :: (Int, Int)} deriving (Show)

type Ticket = [Int]

parseInput :: String -> ([Rule], Ticket, [Ticket])
parseInput s = case splitOn [""] (lines s) of
  [ruleStrings, ["your ticket:", ticket], "nearby tickets:" : otherTickets] ->
    (map parseRule ruleStrings, parseTicket ticket, map parseTicket otherTickets)
  _ -> error "Invalid input"

parseRule :: String -> Rule
parseRule l = case splitOn ": " l of
  [name, rest] -> case splitOn " or " rest of
    [r1s, r2s] -> Rule {ruleName = name, r1 = stringToRange r1s, r2 = stringToRange r2s}
    _ -> error "Invalid input"
  _ -> error "Invalid input"

stringToRange :: String -> (Int, Int)
stringToRange s = case splitOn "-" s of
  [a, b] -> (read a, read b)
  _ -> error "Invalid input"

parseTicket :: String -> Ticket
parseTicket = map read . splitOn ","

ruleToPredicate :: Rule -> Int -> Bool
ruleToPredicate Rule {ruleName = _, r1 = (a, b), r2 = (c, d)} x = (a <= x && x <= b) || (c <= x && x <= d)

errorRate :: [Rule] -> Ticket -> Int
errorRate rules ticket = sum $ filter (\x -> not (any (`ruleToPredicate` x) rules)) ticket

findRuleMap :: [Rule] -> Ticket -> [Ticket] -> [(String, [Int])]
findRuleMap rules ticket tickets =
  map
    ( \r ->
        ( ruleName r,
          foldl
            (\acc (i, col) -> if all (ruleToPredicate r) col then acc ++ [i] else acc)
            []
            (zip [0 ..] columns)
        )
    )
    rules
  where
    validTickets = filter (all (\x -> any (`ruleToPredicate` x) rules)) tickets
    columns = Data.List.transpose (ticket : validTickets)

findMatch :: [(String, [Int])] -> Data.Map.Map String Int
findMatch possible = fst $ findMatch' (Data.Map.empty, possible)

findMatch' :: (Data.Map.Map String Int, [(String, [Int])]) -> (Data.Map.Map String Int, [(String, [Int])])
findMatch' (solution, []) = (solution, [])
findMatch' (solution, possible) = findMatch' (Data.Map.insert foundString foundCol solution, newPossible)
  where
    (foundString, foundCol) = case Data.List.find ((== 1) . length . snd) possible of
      Just (s, [c]) -> (s, c)
      _ -> error "!"
    newPossible =
      filter (\(r, _) -> r /= foundString) $ -- remove the rule name found
        map
          (Data.Bifunctor.second (Data.List.delete foundCol)) -- remove the column from the possible ones
          possible

multiplyDepartures :: Data.Map.Map String Int -> Ticket -> Int
multiplyDepartures fieldMap ticket =
  Data.Map.foldlWithKey
    ( \acc rule col ->
        if "departure" `Data.List.isPrefixOf` rule
          then acc * (ticket !! col)
          else acc
    )
    1
    fieldMap
