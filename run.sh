set -ex

cabal=cabal
base_ghc=$HOME/ghc/ghc-compare-5/_build/stage1/bin/ghc
head_ghc=$HOME/ghc/ghc-compare-1/_build/stage1/bin/ghc

run() {
    echo $config
    mkdir -p $config.dump
    $cabal \
        --store-dir="$(pwd)/dist-$config" \
        build \
        -w "$ghc" \
        --ghc-options="-dumpdir $config.dump" \
        --write-ghc-environment-file=always \
        bench
    local bin="$(cabal --store-dir="$(pwd)/dist-$config" list-bin -w "$ghc" bench)"

    "$ghc" -O -dumpdir $config.dump -ieffectful/bench/ Main \
        -XLambdaCase \
        -XDataKinds \
        -XDerivingStrategies \
        -XTypeFamilies \
        -o Main \
        -fforce-recomp -ddump-to-file -ddump-simpl -ddump-stg-final -ddump-asm \
        -fproc-alignment=64
    bin=./Main

    #perf record -o $config.data $bin
}

config=base ghc="$base_ghc" run
config=head ghc="$head_ghc" run

