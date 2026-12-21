-- @envy schema "1"
IDENTITY = "envy.go@r0"
EXPORTABLE = true

local platform = require("lib.platform")
local versions = require("lib.versions")

local hashes -- version -> platform key -> sha256, populated at the bottom of this file

-- go.dev's own `<os>-<arch>` naming. Windows is amd64 only, as elsewhere in the bundle.
local function platform_key()
  if envy.PLATFORM == "windows" then return "windows-amd64" end
  return envy.PLATFORM .. "-" .. ((envy.ARCH == "arm64") and "arm64" or "amd64")
end

OPTIONS = function() versions.validate(hashes) end

FETCH = function(tmp_dir, opts)
  local key = platform_key()
  return {
    source = "https://go.dev/dl/go" .. opts.version .. "." .. key .. platform.ARCHIVE_EXT,
    sha256 = versions.lookup(hashes, opts.version, key),
  }
end

STAGE = { strip = 1 } -- everything sits under `go/`

PRODUCTS = {
  go = "bin/go" .. envy.EXE_EXT,
  gofmt = "bin/gofmt" .. envy.EXE_EXT,
}

-- Everything go writes lands in its state dir: modules, build cache and `go install`
-- output. Each variable is set rather than left to derive from GOPATH, so a GOMODCACHE
-- or GOBIN in the caller's environment cannot pull a write back out. The module cache
-- stays read-only, as go makes it; `envy state clean go` removes it anyway.
-- GOTOOLCHAIN=local keeps go from fetching a newer toolchain when go.mod asks for one;
-- the manifest pins the toolchain, so go.mod outgrowing it is an error. Only GOBIN joins
-- PATH: `go` itself is reached as a product, through the bin dir.
ENV = function(pkg_dir, pkg_state_dir)
  return {
    GOROOT = envy.path.trim(pkg_dir),
    GOPATH = envy.path.trim(pkg_state_dir),
    GOMODCACHE = envy.path.join(pkg_state_dir, "pkg", "mod"),
    GOCACHE = envy.path.join(pkg_state_dir, "cache"),
    GOBIN = envy.path.join(pkg_state_dir, "bin"),
    GOTOOLCHAIN = "local",
    PATH = { prepend = envy.path.join(pkg_state_dir, "bin") },
  }
end

-- https://go.dev/dl/
-- Hashes come from https://go.dev/dl/?mode=json&include=all.
hashes = {
  ["1.26.12"] = {
    ["darwin-arm64"] =
    "8b4ad658d0e26c675a8ea1577dd19720e0abaa71d1b74745fb780e271889674d",
    ["darwin-amd64"] =
    "2fe7122cfcb50fd1e41e804402900c9ff142bd00aa9e4ffaa0de4f0340b0b5e6",
    ["linux-arm64"] =
    "f9d17b1a3568a74cf5ff519f43de64dd6b90460fb0fc875324b3df8aba991428",
    ["linux-amd64"] =
    "625e6b3f7170876645a980a9c5813c1bba8b3182ba2d06f002b8dcbb599b9f1f",
    ["windows-amd64"] =
    "9c7ccefaccc9865cc5493fb02f6eddc053d45acbc6e86f30ab6c400613d7fcf4",
  },
  ["1.27.5"] = {
    ["darwin-arm64"] =
    "fc3e42ad253316ca380b8c79650e5949a2070035240bcba14020400eef19d2b0",
    ["darwin-amd64"] =
    "830cfc7aa9cac957f03908131bee2a0e0e5d5b22f1596e2b5dcdd8740e1ee597",
    ["linux-arm64"] =
    "6646f0fca41f88090aef3ebbfc2b93a80b33c329f16f8a140302809eea0ebbdb",
    ["linux-amd64"] =
    "174b28eaedab04ef98bf14ee72d24122d14f66fcde618c76028b61d9f88fff91",
    ["windows-amd64"] =
    "d32fac0b088b92c35df5c230fd5e8a71f3b68c5196c5c53dd349cbcb989e1847",
  },
}
