-- @envy schema "1"
IDENTITY = "envy.protobuf@r3"
EXPORTABLE = true

local github = require("lib.github")
local versions = require("lib.versions")

local hashes -- version -> platform key -> sha256, populated at the bottom of this file

-- protoc uses `aarch_64` (underscore) and a single win64 build for Windows.
local function platform_key()
  return ({
    darwin = "osx-" .. ((envy.ARCH == "arm64") and "aarch_64" or envy.ARCH),
    linux = "linux-" .. ((envy.ARCH == "arm64") and "aarch_64" or envy.ARCH),
    windows = "win64",
  })[envy.PLATFORM]
end

OPTIONS = function() versions.validate(hashes) end

FETCH = function(tmp_dir, opts)
  local key = platform_key()
  return {
    source = github.release_url("protocolbuffers/protobuf", "v" .. opts.version,
      "protoc-" .. opts.version .. "-" .. key .. ".zip"),
    sha256 = versions.lookup(hashes, opts.version, key),
  }
end

-- The zip already has bin/ and include/ at its root.
PRODUCTS = {
  protoc = "bin/protoc" .. envy.EXE_EXT,
  -- The .proto files protoc bundles (descriptor.proto, well-known types).
  protobuf_includes = { value = "include", script = false },
}

-- https://github.com/protocolbuffers/protobuf/releases
-- Release assets carry no checksums; hashes were computed from the downloads.
-- This spec installs the prebuilt `protoc` distribution, not the runtimes.
hashes = {
  ["35.1"] = {
    ["osx-aarch_64"] = "193289af0470c6a1aada357d4fba0bbf8d78bfaac8b5e42ca30af2ef75583de2",
    ["osx-x86_64"] = "537d73604a344ded6fc94e98e07e529d4fe3e4a0b09e59905353950fafc2a1f7",
    ["linux-aarch_64"] = "01bf9d08808c7f96678b63f4bd8efa559bb4f83d5a7a270d5edaf507f9d5d9cf",
    ["linux-x86_64"] = "6930ebf62bd4ea607b98fff052596c6ee564b9835b4ce172c75a3f53ae9d91b7",
    win64 = "5d3ff218d7d91eea95f7569bcb5a98f3030f8996d44151279d9772edcff76082",
  },
  ["36.1"] = {
    ["osx-aarch_64"] = "de56d57afe30c5d191b11d24ff93dd4025728d7fb43b773886b2d3613e0bdbb2",
    ["osx-x86_64"] = "ee2c5496e4af0aa6a224894bc0f7025145260e004d890487d510725ce8b473eb",
    ["linux-aarch_64"] = "237a68856edf1bd28b6204bddd0596c1cf46d298bc29c620012540b2e44c73e7",
    ["linux-x86_64"] = "c4bc672d9d49214dc8cafdceadf4df92182d6ca8e3ec65a56b2d7de5602669b4",
    win64 = "390e515cb456e6a978553bdb57baf087b054885077fd6da7f7ff0160279c07d6",
  },
  ["36.2"] = {
    ["osx-aarch_64"] = "9cd98a532c5c5e0c4161314de0225de27e4c8a323917b6ea7b1b714d3ae23466",
    ["osx-x86_64"] = "228cc7add4616cc14ca5e80dee83209d44449a7aee95a914ae748fa374efb078",
    ["linux-aarch_64"] = "8b8f18bd2b30346efbc698dd5a73dd7c805f3ef8380f6dfc95c768f3f1852f6a",
    ["linux-x86_64"] = "121f6c7afe1d4d0e3ea6aab9432038599250134cbf4474cb1167d2c7decd4278",
    win64 = "f0c128dc0d8492eceece83bb459a4c0e316764b929ffbf1aa416357fd644edd3",
  },
  ["37.1"] = {
    ["osx-aarch_64"] = "54960dc0dd71d714d653ec2050bd3f3b0e8393f4c3f174dffc89445e5cee601f",
    ["osx-x86_64"] = "47eb86a5ea0eed207916b81534774ab046036a66c2678cc3c2310c41cda9c2ed",
    ["linux-aarch_64"] = "9a7af4dd2e1fbfd72d84cf8c98733198d0aae28966871e57dca5e90236cc7462",
    ["linux-x86_64"] = "46f17ec11a31c78aee697c1e588924b8a3c85d72ffbd10690f6b617a331e4bd8",
    win64 = "45c8ba4bd45cee831504da9a1bd410e5c50e3a48bf658553de5586071e7640c0",
  },
}
