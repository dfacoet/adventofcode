module Year2020.Day18 (part1, part2) where

import qualified Data.Char as Char
import Data.Functor.Identity (Identity)
import Text.Parsec ((<|>))
import qualified Text.Parsec as Parsec

part1 :: String -> String
part1 = show . sum . map eval . parseInput exprFlat

part2 :: String -> String
part2 = show . sum . map eval . parseInput exprRev

-- 2990026645517 too low

data Exp
  = Dig Int
  | Par Exp
  | Mul Exp Exp
  | Add Exp Exp
  deriving (Show)

-- Parsing using Parsec
-- Keeping the imports explicit for learning purposes, except <|>

-- Parsing stream type String into Exp, with no state () and no monad (Identity)
-- same as Parsec.String.Parser Exp, or Parsec.Parsec String ()
type Parser = Parsec.ParsecT String () Identity Exp

lexeme :: Parsec.ParsecT String () Identity a -> Parsec.ParsecT String () Identity a
lexeme p = p <* Parsec.spaces

parseInput :: Parser -> String -> [Exp]
parseInput p = map (either (error . show) id . Parsec.parse p "") . lines

-- shared, regardless of precedence
addOp :: Parsec.ParsecT String () Identity (Exp -> Exp -> Exp)
addOp = lexeme (Add <$ Parsec.char '+')

mulOp :: Parsec.ParsecT String () Identity (Exp -> Exp -> Exp)
mulOp = lexeme (Mul <$ Parsec.char '*')

digit :: Parser
digit = lexeme $ Dig . Char.digitToInt <$> Parsec.digit

-- no op precedence
exprFlat :: Parser
exprFlat = foldl step <$> term <*> Parsec.many ((,) <$> (mulOp <|> addOp) <*> term)
  where
    step acc (f, t) = f acc t
    -- sub parsers
    term = digit <|> parenthesis
    parenthesis = Parsec.between (lexeme $ Parsec.char '(') (lexeme $ Parsec.char ')') exprFlat

-- "reverse" precedence: + comes first
exprRev :: Parser
exprRev = foldl step <$> addExpr <*> Parsec.many ((,) <$> mulOp <*> addExpr)
  where
    step acc (f, t) = f acc t
    --
    addExpr = foldl step <$> term <*> Parsec.many ((,) <$> addOp <*> term)
    term = digit <|> parenthesis
    parenthesis = Parsec.between (lexeme $ Parsec.char '(') (lexeme $ Parsec.char ')') exprRev

-- Evaluating
eval :: Exp -> Int
eval (Dig n) = n
eval (Par e) = eval e
eval (Mul a b) = eval a * eval b
eval (Add a b) = eval a + eval b
