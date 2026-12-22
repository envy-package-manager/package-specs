-- @envy schema "1"
IDENTITY = "envy.gn@r5"
EXPORTABLE = true

local versions = require("lib.versions")

local hashes -- git revision -> platform key -> sha256, populated at the bottom of this file

-- CIPD platform names, exactly as they appear in the download path.
local function platform_key()
  if envy.PLATFORM == "darwin" then
    return (envy.ARCH == "arm64") and "mac-arm64" or "mac-amd64"
  elseif envy.PLATFORM == "linux" then
    return (envy.ARCH == "x86_64") and "linux-amd64" or "linux-arm64"
  end
  return "windows-amd64"
end

-- GN cuts no releases and carries no version number: upstream builds one CIPD
-- package per git revision, so the option is a revision and the hash table is
-- keyed by it rather than by a version.
OPTIONS = function()
  envy.options({ ref = { required = true, choices = versions.list(hashes) } })
end

FETCH = function(tmp_dir, opts)
  local key = platform_key()
  return {
    source = "https://chrome-infra-packages.appspot.com/dl/gn/gn/" .. key ..
        "/+/git_revision:" .. opts.ref,
    -- The URL ends in the revision, so name the download to make it a zip.
    dest = "gn.zip",
    sha256 = versions.lookup(hashes, opts.ref, key),
  }
end

-- Every platform's zip holds the bare binary plus CIPD's own `.cipdpkg/`.
PRODUCTS = { gn = "gn" .. envy.EXE_EXT }

-- https://chrome-infra-packages.appspot.com/p/gn/gn
-- Revisions of https://gn.googlesource.com/gn. CIPD publishes no checksums, so
-- hashes were computed from the downloads.
hashes = {
  -- 2026-07-13 "Replace OutputFile with StringAtom under the hood"
  ["10d3ab4387f7f4ad0d3fb9d626218a6e09e71d86"] = {
    ["linux-amd64"] = "5758c43bcf5035987f85a21272e28a89ab3198da21d2c1fdc47c6978aa9ab5ac",
    ["linux-arm64"] = "677da954d6f0492b20e9b17112980a70421927f0011d5faeaf4ab302d51ff067",
    ["mac-amd64"] = "17e27b08c3c34e9d1ebc80faebc73453fa5e9be48c0ba6695b56183c245184bd",
    ["mac-arm64"] = "38804d8ff18dbf3fef6de32fb37f4977a4e18f4bc887c1f6d6084349789d7667",
    ["windows-amd64"] = "4b2c416aeed92aebb11446b00be5d15885b2c6f17f2ca80955d3309c2a62ea3e",
  },
  -- 2026-08-31 "Fix EditCommandTest.ShardSubcommand"
  ["a99d46a9d04c770d6bb87387058e1d7b151758ce"] = {
    ["linux-amd64"] = "a0ff30ac34026b49a25b75545e58f7bfa239364edd11caf12bdb8bd8a35d629c",
    ["linux-arm64"] = "f96206c102f15d6c50ef675a9c65279598287740fa986836504615b0fc25f417",
    ["mac-amd64"] = "477f1b4dbdd15047ab11431b0e2ef6551538d0ad93a6b9ad8332fe5e0b2aefdb",
    ["mac-arm64"] = "fd8d59ef41bd4f64acd5a21a049f5191b9df95bb25850e71d45787f9c6b62fc5",
    ["windows-amd64"] = "6fab25d350c84c0a8b58bbcf565f63478c6044a6f507b9715c0815906fbab3bc",
  },
  -- 2026-09-17 "When suggestions have a known includer target, don't complain that
  -- they don't resolve to a single target."
  ["127dd2a6d582528d6d61c4d838dc17385ef31abd"] = {
    ["linux-amd64"] = "2529a6e618be13d05b761a1b5b5e2f0c8bd3e5c592d0c8bf16afed12b6314f12",
    ["linux-arm64"] = "6f82a33452575e7376c99c55c5a5be46816fa0606cde4314d773bdeda5a3be5b",
    ["mac-amd64"] = "5755124082a2da1cc1197fe4eaf1c784330170196b13220d7578fc79d53fe954",
    ["mac-arm64"] = "abbf70538595588cb5ee222f65ecf2f9055ecfd1b54475be4d7a02b32631693a",
    ["windows-amd64"] = "0457c2f6456ed1a110f42ce841dde7c6fde53ff513f71db50c3b08e2d0d8ff47",
  },
  -- 2026-10-15 "Add check_includes_strict_exceptions configuration to .gn"
  ["f90c3d9df882a9da4a66457f47dd3d99b3df3dd5"] = {
    ["linux-amd64"] = "b2307ab5611fef6d854912fb00c4cb013dc43d352452185b6138aa077f2ef4e6",
    ["linux-arm64"] = "b1035d577b931188d31dca4252585f57e45dca08363a42acf0ca7792be329073",
    ["mac-amd64"] = "a647a1b469bd0f635f30f46996ec315a3bc9ba7f9ec0138ce18fcdf7b97a4c17",
    ["mac-arm64"] = "96cc060cc1334ac58c33e5c8c7acf20640b47922f7cd3ff3ccd5f8a7c91049ab",
    ["windows-amd64"] = "549fa166dff1c867e48d245c982806641103603882124cb37f5a90a571cdc806",
  },
  -- 2026-10-22 "Improve StringOutputBuffer to act more like an o(string)stream"
  ["938087829fcbcc8fd87835ee301dd522c7637685"] = {
    ["linux-amd64"] = "2d755b51f98e70a8d13cad6ec3b4c3b03fa5df0e657fcd0c444dedb4f2276de8",
    ["linux-arm64"] = "0a23741570936915edec2994d05ed9f4302e4609f3aba6975b1d97ebf54faccb",
    ["mac-amd64"] = "ff9d6afcadf79621840f2fb1a4d6dd62a1bffb5c677cfa0a4416abf2528947a3",
    ["mac-arm64"] = "a61b46e5e40a8c7b152c7509defb4194153a1ffa51c257732f892a2968752ce9",
    ["windows-amd64"] = "819f01138f8c4530b71f9316c7d16dd9e1f8cc5d72aa08a6e19980f05c857879",
  },
  -- 2026-11-17 "Remove undefined declarations in src/gn headers"
  ["f126a26ef94d5c4620d0e7d06e2390bc621d846a"] = {
    ["linux-amd64"] = "2f4a30c4071a4d2ae0fe541585f3118407a97bdc060bb011c280c44614d17866",
    ["linux-arm64"] = "9dfb06d3e46a4a0f21aab53d04ff5b9c67fb5f6af907d0d0d23bf63289d0f758",
    ["mac-amd64"] = "2d3995e7765f71994e166936ad558906cd4d6dfab633fa7fb3d8586e24eb91ad",
    ["mac-arm64"] = "a6674b4c75702e3301740905758ffe9db6146755d6f115ff1abe45ebde4e0586",
    ["windows-amd64"] = "0990e3a9f458fd8713e724f6916145df030e26ba4ecee5a237bc6ad41a2319b0",
  },
  -- 2026-12-20 "Fix foreach() leaking shadowed outer-scope variables"
  ["03c15cfc6da5480fb7c14c412fb8c169cc26019d"] = {
    ["linux-amd64"] = "cfe8cb3bf26b01d3f4330b515308a3418c7bda504f762f1d3a514f62bc049304",
    ["linux-arm64"] = "352197c3f4fba70cd31758f1c615d8a4ef97b8c8c06ccfa4b0a73939209f4e02",
    ["mac-amd64"] = "cbf7fba5521d7d022ada10b2ba9e4e1eafdd26f6a280487e23dd11f74d30dcd1",
    ["mac-arm64"] = "5457ecd411c8c7d4b4d5777e3a324a4f27b828504d1b9ee563f9371498d068ae",
    ["windows-amd64"] = "6a37fc805129875956499ead1df575fcdd518f93ffe5ca095bb0061a52b1760c",
  },
}
