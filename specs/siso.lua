-- @envy schema "1"
IDENTITY = "envy.siso@r0"
EXPORTABLE = true

local versions = require("lib.versions")

local hashes -- version -> { ref, platform key -> sha256 }, populated at the bottom of this file

-- CIPD platform names, exactly as they appear in the download path.
local function platform_key()
  if envy.PLATFORM == "darwin" then
    return (envy.ARCH == "arm64") and "mac-arm64" or "mac-amd64"
  elseif envy.PLATFORM == "linux" then
    return (envy.ARCH == "x86_64") and "linux-amd64" or "linux-arm64"
  end
  return "windows-amd64"
end

OPTIONS = function() versions.validate(hashes) end

-- Siso's releases are `siso/v<version>` tags in chromium's build repo, with no
-- artifacts of their own; CIPD builds one package per revision, so the download names
-- the tag's revision.
FETCH = function(tmp_dir, opts)
  local key = platform_key()
  return {
    source = "https://chrome-infra-packages.appspot.com/dl/build/siso/" .. key ..
        "/+/git_revision:" .. hashes[opts.version].ref,
    -- The URL ends in the revision, so name the download to make it a zip.
    dest = "siso.zip",
    sha256 = versions.lookup(hashes, opts.version, key),
  }
end

-- Every platform's zip holds the bare binary plus CIPD's own `.cipdpkg/`. A local build
-- writes only into its build dir; the per-user `-cache_dir` serves only
-- `-local_cache_enable` and remote execution, and no variable moves it.
PRODUCTS = { siso = "siso" .. envy.EXE_EXT }

-- https://chromium.googlesource.com/build/+refs (tags/siso/v*)
-- https://chrome-infra-packages.appspot.com/p/build/siso
-- `ref` is the tag's revision (`envy git-resolve https://chromium.googlesource.com/build
-- tags/siso/v<version>`). CIPD publishes no checksums, so hashes were computed from the
-- downloads.
hashes = {
  ["1.6.9"] = { -- 2026-11-06
    ref = "59d84e3b054313652b74928f5a9c550f4a951723",
    ["linux-amd64"] = "5ab41afd623e8d14a99aa0c750ba63507c8ba4c1dbfa67e89fce11be54035894",
    ["linux-arm64"] = "c948cbba14dd5b2ef264c01751bf1dfa1ce7e60c67337e954b27b46b4cbe431a",
    ["mac-amd64"] = "7c9b2a1b8a4de2b56b73fc89a7b41c259643249b46810de4ae4acde1ec78ab6b",
    ["mac-arm64"] = "9693628631970b833a50d11902b028cac6db23fb1d4977238abcf60842b3ff86",
    ["windows-amd64"] = "b7af7c89524acb37458ea4c0561a8c18973d1ea457b77909226bb9e0e8cb0c3d",
  },
  ["1.6.15"] = { -- 2026-12-15
    ref = "6d0fd8fbce946f044965a12fee63060cc927afe7",
    ["linux-amd64"] = "51cf2e777513e5f054b5d5a2708c894a2c6c2487fdfed2f3726baa90abe3641a",
    ["linux-arm64"] = "094dbf446e0b5027232a286d30d6ee4a3957adbb242b8f34d974f0a7f4a90b28",
    ["mac-amd64"] = "7a9fd3f6ccfb3f4d48df58c24be44c3dab6fa22e6feac1cfb6b9f6ebd60f81df",
    ["mac-arm64"] = "7d695eddddc0d69741c995ea76f0138506becb9b14b3e5a6323d7f5002e7eff4",
    ["windows-amd64"] = "00a17c65ca5eb2805ec6e3d8a679cbb2683a84574c3e50323be080e9a85bd2a1",
  },
}
