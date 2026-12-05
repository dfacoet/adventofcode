module Year2020.Day14 (part1, part2) where

import qualified Data.Bits
import qualified Data.List.Split
import qualified Data.Map

part1 :: String -> String
part1 = show . sum . map snd . Data.Map.toList . executeOne . parseInput

part2 :: String -> String
part2 = show . sum . map snd . Data.Map.toList . executeTwo . parseInput

data MaskBit = One | Zero | NoBit deriving (Show)

data Instruction = Mask [MaskBit] | Write Int Int deriving (Show)

parseInput :: String -> [Instruction]
parseInput s =
  map
    ( \l -> case Data.List.Split.splitOneOf " []" l of
        ["mask", "=", maskString] ->
          Mask (map readMaskBit maskString)
        ["mem", a, "", "=", v] -> Write (read a) (read v)
        _ -> error ("Invalid line " ++ l)
    )
    (lines s)

readMaskBit :: Char -> MaskBit
readMaskBit c = case c of
  '1' -> One
  '0' -> Zero
  'X' -> NoBit
  _ -> error "Invalid mask bit"

executeOne :: [Instruction] -> Data.Map.Map Int Int
executeOne is =
  fst $
    foldl
      ( \(memory, mask) i -> case i of
          Mask newMask -> (memory, newMask)
          Write address value -> (Data.Map.insert address (applyMaskOne mask value) memory, mask)
      )
      (Data.Map.empty, [])
      is

applyMaskOne :: [MaskBit] -> Int -> Int
applyMaskOne mask n =
  foldl
    ( \n (b, m) -> case m of
        One -> Data.Bits.setBit n b
        Zero -> Data.Bits.clearBit n b
        NoBit -> n
    )
    n
    (zip [0 ..] (reverse mask))

executeTwo :: [Instruction] -> Data.Map.Map Int Int
executeTwo is =
  fst $
    foldl
      ( \(memory, mask) i -> case i of
          Mask newMask -> (memory, newMask)
          Write address value ->
            ( foldl
                (\memory' a -> Data.Map.insert a value memory')
                memory
                (applyMaskTwo mask address),
              mask
            )
      )
      (Data.Map.empty, [])
      is

applyMaskTwo :: [MaskBit] -> Int -> [Int]
applyMaskTwo mask n =
  foldl
    ( \ns (b, m) -> case m of
        One -> map (`Data.Bits.setBit` b) ns
        Zero -> ns
        NoBit -> concatMap (\n' -> [Data.Bits.setBit n' b, Data.Bits.clearBit n' b]) ns
    )
    [n]
    (zip [0 ..] (reverse mask))
