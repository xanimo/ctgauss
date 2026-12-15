# setup

everything here was installed on ubuntu 24.04 x86_64 with gcc 13.3.0, clang 18.1.3 and valgrind 3.22.0 from the distribution. the versions below are the ones the results in REPORT.md came from.

## cbmc 6.4.1

```
curl -LO https://github.com/diffblue/cbmc/releases/download/cbmc-6.4.1/ubuntu-24.04-cbmc-6.4.1-Linux.deb
sudo apt install ./ubuntu-24.04-cbmc-6.4.1-Linux.deb
```

## python side: z3 5.5.0.0, cvc5 1.5.0, mpmath 1.4.1

```
pip install z3-solver==5.5.0.0 cvc5==1.5.0 mpmath==1.4.1
```

## binsec 0.11.3 with bitwuzla 0.11.1

with libgmp-dev installed from apt, the GMP step and `--no-depexts` are not needed. without apt, build GMP 6.2.1 from the alisw/GMP mirror into /usr/local first.

```
curl -L -o /usr/local/bin/opam https://github.com/ocaml/opam/releases/download/2.3.0/opam-2.3.0-x86_64-linux
chmod +x /usr/local/bin/opam
opam init --bare -n            # add --disable-sandboxing if bubblewrap is missing
opam switch create binsec ocaml-base-compiler.4.14.2
eval $(opam env --switch=binsec)
opam install binsec.0.11.3 unisim_archisec    # unisim_archisec 0.0.14 is the x86-64 decoder
curl -LO https://github.com/bitwuzla/bitwuzla/releases/latest/download/Bitwuzla-Linux-x86_64-static.zip
unzip Bitwuzla-Linux-x86_64-static.zip && sudo cp Bitwuzla-Linux-x86_64-static/bin/bitwuzla /usr/local/bin/
```

## lean 4.37.0-rc2 with mathlib 55067106

```
curl -sSf https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh | sh -s -- -y --default-toolchain none
cd item4/lean
lake exe cache get      # prebuilt mathlib from cache.mathlib.org, about 5 GB unpacked
lake build              # about 5 minutes on two cores
lake env lean Check.lean
```

the network hosts used were github.com, release-assets.githubusercontent.com, pypi, opam.ocaml.org, release.lean-lang.org, releases.lean-lang.org and cache.mathlib.org.
