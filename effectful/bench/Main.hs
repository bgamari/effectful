{-# LANGUAGE CPP #-}
module Main (main) where

import FileSizes

#ifdef VERSION_criterion
import Criterion
import Criterion.Main
#endif

#ifdef VERSION_tasty_bench
import Test.Tasty.Bench
#endif

import Countdown

main :: IO ()
main = defaultMain
  [
    --bench "hello" $ nf countdownRef 1000000000
    bgroup "filesize" $ map filesize  [1000, 2000, 3000]
  ]

filesize :: Int -> Benchmark
filesize n = bgroup (show n)
  [ bench "reference" $ nfAppIO ref_calculateFileSizes (take n files)
  , bgroup "effectful"
    [ bench "shallow" $ nfAppIO effectful_calculateFileSizes (take n files)
    , bench "deep"    $ nfAppIO effectful_calculateFileSizesDeep (take n files)
    ]
  ]
  where
    files :: [FilePath]
    files = repeat "effectful.cabal"

