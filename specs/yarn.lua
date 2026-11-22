-- @envy schema "1"
IDENTITY = "envy.yarn@r0"
EXPORTABLE = true

require("lib.needs_envy_0_8")(IDENTITY)

local versions = require("lib.versions")

local hashes -- version -> sha256, populated at the bottom of this file

-- Yarn runs on whichever node the project provides: list envy.node (or any spec with a
-- `node` product) beside it.
DEPENDENCIES = { { product = "node", needed_by = "install" } }

OPTIONS = function() versions.validate(hashes) end

-- Each release is one self-contained script, the same file corepack fetches. It is
-- CommonJS, so it is saved as `.cjs`: the nearest package.json decides how node reads a
-- `.js`, and a project-local cache can sit under one that says "module".
FETCH = function(tmp_dir, opts)
  return {
    source = "https://repo.yarnpkg.com/" .. opts.version .. "/packages/yarnpkg-cli/bin/yarn.js",
    sha256 = hashes[opts.version],
    dest = "yarn.cjs",
  }
end

PRODUCTS = {
  ["yarn.cjs"] = { value = "yarn.cjs", script = false },
  yarn = { command = { "{{node}}", "{{yarn.cjs}}" } },
}

-- Yarn's global folder holds its shared package cache and metadata; it would otherwise
-- be ~/.yarn/berry.
ENV = function(pkg_dir, pkg_state_dir)
  return { YARN_GLOBAL_FOLDER = pkg_state_dir }
end

-- https://github.com/yarnpkg/berry/releases
-- Upstream publishes no sha256; hashes were computed from the downloads, and match
-- `package/bin/yarn.js` in the npm registry's `@yarnpkg/cli-dist` tarball.
hashes = {
  ["4.17.1"] = "471ffb15e0523663865bbf46a69e7d157ecf532412eb436c48dfab6e3f2abe88",
  ["4.18.0"] = "fb8b1d20be72a0b544a35bcec4c7ed0ff55a9b173c01f191b02ba164b2051db5",
  ["4.18.1"] = "a28ad591febb769f939c11f82f89bacad0b0fac0c884d3b78fa2aaaee970907e",
  ["4.19.0"] = "070ffef2a2b6877cd871864c16e29e8dd64a1a69cb493aaf4836c9d53c143163",
}
