# envy package specs

First-party [envy](https://github.com/envy-package-manager/envy) package specs. The repo
is one envy bundle: `envy.package-specs@r13`. Needs envy 0.9.1 or newer, the release
`examples/envy.lua` pins and CI installs with.

## Use

```lua
-- your envy.lua
BUNDLES = {
  ["first-party"] = {
    identity = "envy.package-specs@r13",
    source = "https://github.com/envy-package-manager/package-specs.git",
    ref = "<commit sha>",
  },
}

PACKAGES = {
  { spec = "envy.cmake@r3", bundle = "first-party", options = { version = "4.5.2" } },
  { spec = "envy.ninja@r0", bundle = "first-party", options = { version = "1.13.2" } },
}
```

`examples/envy.lua` pulls all of them from a local checkout.

## Helpers

`lib/` is public: `envy.loadenv_bundle` reaches it from a manifest, and a spec that
declared this bundle reaches it with `envy.loadenv_spec`. `lib.github` builds
`envy.github@r1` entries, so a manifest names a library in a line rather than spelling
out the spec, the bundle alias and the vendor path every time.

```lua
VENDOR_ROOT = "vendor"

local gh = envy.loadenv_bundle("first-party", "lib.github")

PACKAGES = {
  gh.repo("libb64", "libb64/libb64", "ce864b17ea0e24a91e77c7dd3eb2d1ac4175b3f0"),

  gh.release("nanoprintf", "charlesnicholson/nanoprintf", {
    tag = "v0.8.0", asset = "nanoprintf-v0.8.0.zip", strip = 1,
    only = { "nanoprintf.h" },
    sha256 = "f0a1f76db77c47df9e8a028dec7d3317fa021b16d10691ea80e5d79b56a13109" }),

  gh.repo("hidapi", "libusb/hidapi", "4ebce6b5059b086d05ca7e091ce04a5fd08ac3ac",
          { vendor = "third_party/hidapi", platforms = { "linux" } }),
}
```

Each entry vendors to `<VENDOR_ROOT>/<name>` on its own, with a clone one level down
inside that (`vendor/libb64/libb64`), which is the shape a submodule of the same name
had. Per entry, `vendor = "<dir>"` puts it somewhere else and `vendor = false` leaves it
in the cache. With neither a `VENDOR_ROOT` in reach nor a `vendor` key, the builder says
so and names the entry, rather than leaving envy a name to derive: every entry here shares
the one `envy.github@r1` identity, so a derived name would collide with its siblings and
escalate to an options hash.

`VENDOR_ROOT` is read when a builder runs, not when the helper loads, so it can be set
either side of the `envy.loadenv_bundle` call, and it is read from whichever file reached
the helper — envy hands a bundled module the globals of its caller, so these builders work
the same in a subproject as in a root manifest. envy reads the global itself from the root
manifest alone, and refuses a subproject that sets one the root has not adopted
(`VENDOR_ROOT = envy.subproject("sub").VENDOR_ROOT`). Vendor paths anchor on the root
project either way.

The trailing table holds both halves of an entry: keys `envy.github@r1` declares
(`tag`, `asset`, `sha256`, `strip`, `only`, `archives`, `dest`) become its options, and
anything else (`vendor`, `platforms`, `needed_by`) is a key on the `PACKAGES` entry
itself.

Nothing is handed back in. An entry these builders return has to name a bundle, and the
helper reads the alias the calling file used out of `ENVY_BUNDLE`, which envy seeds into
a module it loads from a bundle.

## Specs

| spec | options | products |
| --- | --- | --- |
| `envy.cmake@r3` | `version` | `cmake` `ctest` `cpack` |
| `envy.doctest-cpp@r0` | `version` | `doctest_cpp_dir` `doctest_cpp_h` |
| `envy.github@r1` | `repo` `ref` `dest` `tag` `asset` `sha256` `strip` `only` `archives` | — |
| `envy.gn@r5` | `ref` | `gn` |
| `envy.go@r0` | `version` | `go` `gofmt` |
| `envy.ninja@r0` | `version` | `ninja` |
| `envy.node@r0` | `version` | `node` `npm` `npx` |
| `envy.protobuf@r3` | `version` | `protoc` `protobuf_includes` |
| `envy.python@r6` | `version` `release` `provide_python` `provide_python3` | `python<maj>.<min>`, plus `python`/`python3` when asked |
| `envy.ruff@r5` | `version` | `ruff` |
| `envy.rust@r0` | `version` `components` `targets` | `cargo` `rustc` `rustdoc` `rustfmt` `cargo-fmt` `cargo-clippy` `clippy-driver`, plus `rust-analyzer` when asked |
| `envy.siso@r0` | `version` | `siso` |
| `envy.swig@r4` | `version` | `swig` `swiglibdir` |
| `envy.ty@r5` | `version` | `ty` |
| `envy.uv@r5` | `version` | `uv` `uvx` |
| `envy.yarn@r0` | `version` | `yarn` |

Prebuilt downloads, except SWIG, which builds from source on Unix against a PCRE2 it
statically links itself, and uses the prebuilt swigwin on Windows. Python comes from
[python-build-standalone](https://github.com/astral-sh/python-build-standalone), so
`release` pins the build and `version` the interpreter. doctest is the amalgamated
`doctest.h` and nothing else: `doctest_cpp_dir` is the package directory to put on a
`-I` line, `doctest_cpp_h` the header inside it. [GN](https://gn.googlesource.com/gn) is
the one spec without a `version` because it cuts no releases: `ref` is a git revision and
the binary comes from that revision's
[CIPD package](https://chrome-infra-packages.appspot.com/p/gn/gn).
[Siso](https://chromium.googlesource.com/build/+/refs/heads/main/siso), Chromium's
Ninja-compatible builder, comes from CIPD too, but its releases are `siso/v<version>`
tags, so it takes a `version` and its hash table records each tag's revision.

Go and Node.js are upstream's own distributions; `npm` and `npx` are commands that run
npm's scripts on that node. Yarn is the single-file release of Yarn 4, and its `yarn`
product is a command that runs it on whichever `node` product the manifest provides; a
manifest naming yarn without a node fails to resolve. Rust is
rustup's components without rustup: `rustc`, `cargo`, the host's `rust-std`, `clippy`
and `rustfmt` always, plus any `components` (`rust-src`, `rust-analyzer`, `llvm-tools`)
and the `rust-std` of each of `targets` (`thumbv7em-none-eabihf`). Nothing reads a
`rust-toolchain.toml` or adds a target later; the manifest entry is the toolchain.

`envy.github@r1` is the odd one out: it names no tool and pins nothing, because the
manifest entry supplies the repository. Two forms, and exactly one of them per entry --
a clone at a commit (`repo` and `ref`, with `dest` naming the directory the clone lands
in) or one release asset unpacked (`repo`, `tag`, `asset` and `sha256`, narrowed by
`strip`, `only` and `archives`, which mean what they mean to `envy.extract_all`). envy
knows an archive by its extension, so an asset that is a zip by another name -- a
CMSIS-Pack `.pack`, a `.whl` -- lands still packed unless `archives` names it
(`archives = { "*.pack" }`). It declares no products because the package is a source tree
rather than a binary: consumers vendor it, or reach it with `envy.package`. A third-party
library that needs build phases of its own still writes its own spec -- this is for the
ones that just need to be in the tree. Manifests usually reach it through `lib.github`
rather than writing the entry out; see above.

## Environment

`envy.go`, `envy.node`, `envy.yarn` and `envy.rust` declare `ENV`, so wherever the tool
runs -- `./bin/cargo`, an activated shell, `envy run --activate` -- what it writes
(modules, registries, build caches, global installs) lands in envy's per-package state
directory, `.envy/state/<spec>/` in the project, rather than your home directory. `envy
init` already gitignores `.envy/`; `envy state` lists the dirs and `envy state clean go`
empties one, Go's read-only module cache included. A package that depends on one of
these gets the same variables in its own build, pointed into that build's temporary
directory, so no two builds share state with each other or with the project. Each
spec's `ENV` says which variables it sets and why.

Pins hold too: `GOTOOLCHAIN=local` keeps go from downloading whatever toolchain a
`go.mod` asks for, and there is no rustup to switch rust's.

Two things stay per-user: Go's telemetry counters, which no variable relocates, and the
header tarballs node-gyp downloads for native addons, since npm warns on every command
about the variable that would move them.

## Layout

```
envy-bundle.lua   bundle identity + spec paths
specs/            one spec per tool
lib/              shared helpers: require("lib.<name>") from a spec in this bundle,
                  envy.loadenv_bundle("<alias>", "lib.<name>") from a manifest
examples/         sample manifest
```

## Adding a version

Every download is hash-verified, so a version only exists once its hashes are recorded.
(`envy.github@r1` records none: its hash rides on the manifest entry, which is why its
release form insists on a `sha256` that envy itself would let you omit.)

1. Get the hashes: a release checksum asset if upstream publishes one (`.sha256`
   sidecars, `SHA256SUMS`, `cmake-<v>-SHA-256.txt`), else download and `shasum -a 256`.
2. Add a `hashes["<version>"]` entry with one hash per platform key. Every platform key
   already in the table needs one.
3. Bump the spec's revision and the bundle's, and update `envy-bundle.lua`, the
   table above and `examples/envy.lua` to match. Consumers pin a spec revision, so
   revving is what lets a manifest ask for the new version.

Conventions: `version` never carries a leading `v` (specs add it to the tag), platform
keys are upstream's own artifact naming, and products are named after the binary. GN's
hash table is keyed by git revision instead, one entry per `ref`. Rust's holds one hash
per version, of that release's channel manifest, which carries the hash of every
component for every target; yarn's and doctest's hold one per version because the one
file serves every platform.

## CI

`.github/workflows/ci.yml` installs every version of every spec `envy-bundle.lua` names,
from an empty cache, on each pull request and nightly: an upstream artifact can move or
vanish without a commit here. It reads the versions out of the specs, so a new one is
covered as soon as its hashes land. A spec whose `OPTIONS` does not constrain exactly one
option to `choices` has to say how to enumerate it in `.github/ci/cases.lua`; CI fails
until it does. A spec that resolves only beside another one (yarn needs a `node`) names
its companion there too. Only the checked-out revisions are tested, since a broken one is fixed by
cutting the next.
