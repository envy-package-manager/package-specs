-- @envy schema "1"
IDENTITY = "envy.node@r0"
EXPORTABLE = true

local platform = require("lib.platform")
local versions = require("lib.versions")

local hashes -- version -> platform key -> sha256, populated at the bottom of this file

-- nodejs.org's own naming. Windows is x64 only, as elsewhere in the bundle.
local function platform_key()
  if platform.WINDOWS then return "win-x64" end
  return envy.PLATFORM .. "-" .. ((envy.ARCH == "arm64") and "arm64" or "x64")
end

OPTIONS = function() versions.validate(hashes) end

FETCH = function(tmp_dir, opts)
  local key = platform_key()
  return {
    source = "https://nodejs.org/dist/v" .. opts.version .. "/node-v" .. opts.version ..
        "-" .. key .. (platform.WINDOWS and ".zip" or ".tar.xz"),
    sha256 = versions.lookup(hashes, opts.version, key),
  }
end

STAGE = { strip = 1 }

-- npm and npx run their own scripts on this package's node rather than through the
-- archive's launchers: a POSIX `#!/usr/bin/env node` symlink would take whatever node
-- is first on PATH, and a Windows `.cmd` puts cmd's parser between npm and its args.
local function npm_script(name)
  return {
    command = function(pkg_dir)
      return { "{{node}}", envy.path.join(pkg_dir, platform.WINDOWS and "" or "lib",
        "node_modules", "npm", "bin", name .. "-cli.js") }
    end,
  }
end

PRODUCTS = {
  node = (platform.WINDOWS and "" or "bin/") .. "node" .. envy.EXE_EXT,
  npm = npm_script("npm"),
  npx = npm_script("npx"),
}

-- npm's default prefix is the node install itself, so without a prefix of its own
-- `npm install -g` would write into the cache. The prefix, npm's cache and corepack's
-- (node 24 and older ship it) all land in the state dir. The npm names are lowercase
-- because npm exports its config to child processes that way, and a second spelling
-- of one name leaves which wins to npm. Node's own dir stays on PATH for the scripts
-- npm runs, which find `node` there.
--
-- node-gyp's header cache stays per-user: its `devdir` is not an npm config, and npm
-- warns on every run about an `npm_config_` name it does not know.
ENV = function(pkg_dir, pkg_state_dir)
  return {
    npm_config_prefix = envy.path.trim(pkg_state_dir),
    npm_config_cache = envy.path.join(pkg_state_dir, "cache"),
    COREPACK_HOME = envy.path.join(pkg_state_dir, "corepack"),
    PATH = { prepend = platform.WINDOWS
        and { envy.path.trim(pkg_dir), envy.path.trim(pkg_state_dir) }
        or { envy.path.join(pkg_dir, "bin"), envy.path.join(pkg_state_dir, "bin") } },
  }
end

-- https://nodejs.org/dist/
-- Hashes come from the `SHASUMS256.txt` in each release directory.
hashes = {
  ["22.24.0"] = {
    ["darwin-arm64"] =
    "f9ae3f7a1f6b2824904a30a5c9bb0b9cd9ef0d8fbc1f1c9545adaa5bc8f071b8",
    ["darwin-x64"] =
    "69056ebc84cffca68420333923a49f5add99040b42d3245d72d55f21b0f09322",
    ["linux-arm64"] =
    "2c80687029b236cb3db838be270e061391b6cee0bf32ac9aa303a3f15c405152",
    ["linux-x64"] =
    "d97f6cf3dcda8aac8401ffc168b0e6b6debb387a10816752e40e4bc88de33fa2",
    ["win-x64"] =
    "4263b6f719b291ceec663d4416100e745429f3981e76eb97d362409e635e3366",
  },
  ["24.24.0"] = {
    ["darwin-arm64"] =
    "b44dda7ea8b483f634fc68905757ce3f75f20a52467d748a12dfc364eb605960",
    ["darwin-x64"] =
    "9f749d88dc6e897408052afabe47634f9543b3f79a1e019324cbc8adba4c4862",
    ["linux-arm64"] =
    "1d72b6c0f94bed300f455af7a57c373b1b899cf6768c51176b336a200db5de31",
    ["linux-x64"] =
    "e18f625c59096773a08eabc889e41a9b44a265478ca3ad36441b66f8216dde17",
    ["win-x64"] =
    "97cde0e6f2bfc44422cdb37ea507ca06f257b8bd70852ee532d44684e46561fc",
  },
  ["26.15.1"] = {
    ["darwin-arm64"] =
    "6c0bb15defe2f5ce840456c1fbb47a9e53a5783ae6a6da0014b73bb81f0d2d20",
    ["darwin-x64"] =
    "ebe87985d5839d0a8e44eadaab59b7beb8c06e5f76edd492c3f00c4859311fc9",
    ["linux-arm64"] =
    "47740c479c839dec174bfffccda8207540211c4d33031759fa168472f2fa6420",
    ["linux-x64"] =
    "382e7f8a496c242fcfa2063d23d7904cb5b0629a6cb059e26548f047511e41ae",
    ["win-x64"] =
    "d2547f11d5f9b9d227c73ae32ce7c47ea9acfdf1fe77421268909c5e0c37de1e",
  },
}
