-- @envy schema "1"
IDENTITY = "envy.python@r6"
EXPORTABLE = true

local github = require("lib.github")
local versions = require("lib.versions")

local hashes -- "<version>+<release>" -> triple -> sha256, at the bottom of this file

-- Linux x86_64 builds target the x86-64-v3 microarchitecture (AVX2).
local function platform_key()
  if envy.PLATFORM == "darwin" then
    return (envy.ARCH == "arm64") and "aarch64-apple-darwin" or "x86_64-apple-darwin"
  elseif envy.PLATFORM == "linux" then
    return (envy.ARCH == "x86_64") and "x86_64_v3-unknown-linux-gnu"
        or "aarch64-unknown-linux-gnu"
  end
  return "x86_64-pc-windows-msvc"
end

local function pin(opts) return opts.version .. "+" .. opts.release end

OPTIONS = function(opts)
  envy.options({
    version = { required = true },
    release = { required = true },
    -- Whether this interpreter claims the bare `python` / `python3` product
    -- names. Off by default so several interpreters can coexist in one
    -- manifest; each always provides `python<major>.<minor>`.
    provide_python = { type = "boolean" },
    provide_python3 = { type = "boolean" },
  })

  if not hashes[pin(opts)] then
    return "unrecorded version+release '" .. pin(opts) .. "'; recorded: " ..
        table.concat(versions.list(hashes), ", ")
  end
end

FETCH = function(tmp_dir, opts)
  local key = platform_key()
  -- Windows builds have no LTO variant.
  local flavor = (envy.PLATFORM == "windows") and "pgo" or "pgo+lto"

  return {
    source = github.release_url("astral-sh/python-build-standalone", opts.release,
      "cpython-" .. pin(opts) .. "-" .. key .. "-" .. flavor .. "-full.tar.zst"),
    sha256 = versions.lookup(hashes, pin(opts), key),
  }
end

-- The archive nests everything under `python/`; `install/` is the prefix.
STAGE = { strip = 1 }

PRODUCTS = function(opts)
  local python = ((envy.PLATFORM == "windows") and "install/" or "install/bin/")
      .. "python" .. envy.EXE_EXT

  return {
    python = opts.provide_python and python or nil,
    python3 = opts.provide_python3 and python or nil,
    ["python" .. opts.version:match("^(%d+%.%d+)")] = python,
  }
end

-- https://github.com/astral-sh/python-build-standalone/releases
-- Hashes come from the `SHA256SUMS` asset in each release. Keys are
-- "<version>+<release>" because an interpreter version is only meaningful
-- alongside the build that produced it; the two options are pinned together.
hashes = {
  ["3.13.14+20260623"] = {
    ["aarch64-apple-darwin"] =
    "3caf9b0084fdbedc6da1c96a53c020f4a0bce35aab15e63e0e0c62ae450b4d7b",
    ["x86_64-apple-darwin"] =
    "1c1389b59727633916612e2e54a11a5f3a5ed41ffc7867294ea3bd71cbf1c6cf",
    ["aarch64-unknown-linux-gnu"] =
    "da311ff9ce8f793618a1b7c4061153b4cd58058529d912c398048f543675cedc",
    ["x86_64_v3-unknown-linux-gnu"] =
    "cb4eeeda8c8d324e1cd504d6061659f3b7a776ce34ff4db00b6037070163bbfe",
    ["x86_64-pc-windows-msvc"] =
    "9ae78c0a2e4babdbcadee9ccbf9c72882f367b922be98eda87f7edba98462afd",
  },
  ["3.14.6+20260623"] = {
    ["aarch64-apple-darwin"] =
    "58ba7c2f7a5bad3031065abaad75f701a3e8b7f83679917c396a850876a48205",
    ["x86_64-apple-darwin"] =
    "8776df867b4710ff3e688c4b123677a4ac53eea3432e74e91c7b26efe5f72c77",
    ["aarch64-unknown-linux-gnu"] =
    "2746a23641001d1e7b7c1cb412b15f60824a8d66f00999a06e84da48b9939179",
    ["x86_64_v3-unknown-linux-gnu"] =
    "1b17c10274a77285112fa2399f0a02ffa77808476645985507f971cc6f366bee",
    ["x86_64-pc-windows-msvc"] =
    "81e1d5e072ec677d05287f09ce7bfcef35e998c2511ee37ae470c477bace967a",
  },
  ["3.13.15+20260825"] = {
    ["aarch64-apple-darwin"] =
    "fc018b3ac9aab396b3884ccda6952d1580fb39d9190ab99c821cf0b4dc896f2f",
    ["x86_64-apple-darwin"] =
    "4e74f9a6bc6b11d900c600bdfb9dc28f92fc389b9fbd96785ff274ea75162aef",
    ["aarch64-unknown-linux-gnu"] =
    "bd46b1c3eeb2122f0421930ea05e1fd69566ae30c0a174bd89f69d856a65ebd0",
    ["x86_64_v3-unknown-linux-gnu"] =
    "63bbf2795ff3460555d6ac26d3e5cf141626d93a6fcea032e2c67f7c708af298",
    ["x86_64-pc-windows-msvc"] =
    "ae38f063f29c65c7bc7f0baf616b2c33db09221b5fddf9e1f52a8ac76125cb15",
  },
  ["3.14.7+20260825"] = {
    ["aarch64-apple-darwin"] =
    "9cc1dd70274721d2643b6bb8b59bf7544de6d0417b9645cae49fbfae7ce13bdc",
    ["x86_64-apple-darwin"] =
    "2e8e51bfb062360314e6aa4c667e3436531bdd314c43cdbfe1d8c900aed15254",
    ["aarch64-unknown-linux-gnu"] =
    "5732edd2766c9ae25046f3c520b0f91ebca28cc857e440a50f79e2235c796c26",
    ["x86_64_v3-unknown-linux-gnu"] =
    "7f4aeabc079f415eaa6f299fcee1ee8d609e38bbb94b1e2bebe8026b80f68d98",
    ["x86_64-pc-windows-msvc"] =
    "f042d41ce45bbec95a608f522861707133afabc372758a09cfe5895a1f85d426",
  },
  ["3.13.15+20260901"] = {
    ["aarch64-apple-darwin"] =
    "46685a8e6dbad3e94534e0d73f483d08149867707200aa39e99690b76002053f",
    ["x86_64-apple-darwin"] =
    "9ed4c06a2f276f523638b3c9a420fad932dcb1e8f0c740da47d7701281dc065a",
    ["aarch64-unknown-linux-gnu"] =
    "4e3896e4eb9313112d0c5256602f1ae395b499d64c6dccc9770eb12932df1fa2",
    ["x86_64_v3-unknown-linux-gnu"] =
    "1a358d3a42bec27960c24f3a6f4178af00610f152c57ae7a590266908ba5b792",
    ["x86_64-pc-windows-msvc"] =
    "b8630abcc99a26f3c3ed4022664d9c741fc14a6b8fbfc88a489b25f8de67f85e",
  },
  ["3.14.7+20260901"] = {
    ["aarch64-apple-darwin"] =
    "185fa676e14b648bd736ce7f20f9b11e201131b3216ec5a39d4ecd8ab8a71112",
    ["x86_64-apple-darwin"] =
    "8e4dacf2d3e6682ad2947b7d96a062f721452e2d1ccbbfd762d2bfe985076cae",
    ["aarch64-unknown-linux-gnu"] =
    "46d34f9dbcc7699110d4b74a83103e4056ad0045a62d5cfb6abbad278f022d01",
    ["x86_64_v3-unknown-linux-gnu"] =
    "6f85ed6030d6a39b7af60f32ad0819700e394482994b1ef312602d688d604c1a",
    ["x86_64-pc-windows-msvc"] =
    "5363ec4aab59c24417f9877217aae95ca17f9ae6eb99c3bbfb25e4a76dcadafe",
  },
  ["3.13.16+20261013"] = {
    ["aarch64-apple-darwin"] =
    "3497822d8bf4884bc79258f62668f985654d03d40ec74da4ca9ae7a5667c4362",
    ["x86_64-apple-darwin"] =
    "2a36086baac5e4584b59d4638df04a1c348244b276829125f1aa038ab97a1ce6",
    ["aarch64-unknown-linux-gnu"] =
    "e9dce338e30a508f1549081d314953417858f474c42e54919131ef3986398f79",
    ["x86_64_v3-unknown-linux-gnu"] =
    "3d621f22b88b95211ebde067b65e597bc5988e2e4f703cbb611618e91b386582",
    ["x86_64-pc-windows-msvc"] =
    "784db2d7087fbecf1e0b807f908f2846de039e107e4195736039c8a217884b46",
  },
  ["3.14.8+20261013"] = {
    ["aarch64-apple-darwin"] =
    "5806ddb9d95d73796c87e1aeb45bf7ec984d08ae9eb94f9020436052b32ce498",
    ["x86_64-apple-darwin"] =
    "193223f1380c93f62dda1d2b1f08ac46c0de5a57e51ab9946598d5d88e10742b",
    ["aarch64-unknown-linux-gnu"] =
    "45fe97bf0d07d7cef3fee5f1cab6e4a7d7e99a22e0d5f842e005ef61a9656c73",
    ["x86_64_v3-unknown-linux-gnu"] =
    "b4aff91f0df1b4cb302d5e889400e74b5daf576c1ef985e012be8eed4171a34a",
    ["x86_64-pc-windows-msvc"] =
    "2ce5a489c8a5960b24e3d8f1227639300963a13b25588970ca164f8a719deac3",
  },
  ["3.15.0+20261013"] = {
    ["aarch64-apple-darwin"] =
    "08b94dbdc1d64613ddc832c6db205d8ae76aa183ff1bc767501e7780841a8484",
    ["x86_64-apple-darwin"] =
    "ebd19979a55f81883b345ffedc4de90ef2e0b01397a447dd5b03a875ee23fa04",
    ["aarch64-unknown-linux-gnu"] =
    "0d471dde53ea01fc68ac72b3dc698521a4c9e705bfa7e71bde1eccf4ed896585",
    ["x86_64_v3-unknown-linux-gnu"] =
    "6e08e7057ba1d6798a85311566a9a2d8c766788b92c59502bdc8b8910ad4c718",
    ["x86_64-pc-windows-msvc"] =
    "6facc31c890633397cd1701a6e366be053d3d5053abbff2d219e2df96e066a44",
  },
  ["3.13.18+20261026"] = {
    ["aarch64-apple-darwin"] =
    "5706f1fdf82f7ea10b56a9b9cbadfa5f372010568a9794f19e0af4c48d975f34",
    ["x86_64-apple-darwin"] =
    "3b07eb16ae3d4f15e71ba5173f5ebf98156a4fbb1fc62a531b680efadff28feb",
    ["aarch64-unknown-linux-gnu"] =
    "069e9ae72f35f8ac743e1dad224417b07a3728971bc8333fe08b78e4c24bee12",
    ["x86_64_v3-unknown-linux-gnu"] =
    "8309cbd90fc1741c13d659f91b0dac1fea2db5ed747c6b368dbd21fd9923f7c6",
    ["x86_64-pc-windows-msvc"] =
    "cc35b06b48ae8f854a49c7be3b0cbebf6f822d965ffe0662ccff4713d20f3157",
  },
  ["3.14.10+20261026"] = {
    ["aarch64-apple-darwin"] =
    "137db511241f7693ddc57586af1744c7b6375982ab4c31c4a82d10115657d462",
    ["x86_64-apple-darwin"] =
    "efce6e258263296b5a5476ab982b721590c7d25eac7636785a1a46d9bf1cf46b",
    ["aarch64-unknown-linux-gnu"] =
    "2c2b62b6e02a1717b408c30d49a8bf293b280b2b4a22bb948f9b85ecc1f5ce54",
    ["x86_64_v3-unknown-linux-gnu"] =
    "33baa6ac5bf6b532d89ae77e73dbc9ad20d50d88cce546b90441e4349cdce2b8",
    ["x86_64-pc-windows-msvc"] =
    "7a828feea84763362f5e56031a12eee5d2697196ccf987b21ccce5ec9ad4a00f",
  },
  ["3.15.2+20261026"] = {
    ["aarch64-apple-darwin"] =
    "17a41099bba8c18c45c527580014e75dc7a77300f619d7f5cdfecc57aca06f39",
    ["x86_64-apple-darwin"] =
    "f3ded442ab28d88ef625b54e936a5c45c9a444763d3f9f02c8653e11f0d99688",
    ["aarch64-unknown-linux-gnu"] =
    "b3fc351d2271f6c0b3c6d2b423043771dfcb5267053512b8aebba195dad110e9",
    ["x86_64_v3-unknown-linux-gnu"] =
    "03824b4b32d5c14c422b641d41540d4bf32621bb11fbb72286ff7574db066ed6",
    ["x86_64-pc-windows-msvc"] =
    "5fc81405bbe4d0372302970372cde44fa0d755a0148a7d291168fba3e605a2f5",
  },
  ["3.13.18+20261110"] = {
    ["aarch64-apple-darwin"] =
    "11c316dfa24e1184e91de3c1434ed1d3e986c30b2d7a0273257067efe611a677",
    ["x86_64-apple-darwin"] =
    "a942bf40b7c1219bd05f57b5d449eff5c79fb5cadb781f3d08a8fa27a170e436",
    ["aarch64-unknown-linux-gnu"] =
    "160b0ca941266cd8f0e0dda7fd355ce1089df50d15853ea8cd99f4599067db39",
    ["x86_64_v3-unknown-linux-gnu"] =
    "a90849ebf4588dcc6805b731871355d16ffb42c458c4d3ae930640389ac867a1",
    ["x86_64-pc-windows-msvc"] =
    "1ec789d7dd44b9551673b6abea4194ae0b0a77a66a18a96faf2aca3f0ce61757",
  },
  ["3.14.10+20261110"] = {
    ["aarch64-apple-darwin"] =
    "d14291578918474f3b02d2530c90dcba30efa7ccc0e3b01ae1bfeebbbbcd9f6a",
    ["x86_64-apple-darwin"] =
    "d03fefb70eca64498bf045da3e7b81c531dfa94524ba25fda8ccca5c8d536d04",
    ["aarch64-unknown-linux-gnu"] =
    "7e6b0d554a93c15186993ee0254c54a590a1dcc8aaf0564f3ada3d76a1d331da",
    ["x86_64_v3-unknown-linux-gnu"] =
    "85362da10ec861de23b66ead5c2ca67d235a3f52f3208481a131cab0279d9fd9",
    ["x86_64-pc-windows-msvc"] =
    "362018de5d1db9567072c6672a211d9c7e024cf8c42fc11183079c773dd0956a",
  },
  ["3.15.2+20261110"] = {
    ["aarch64-apple-darwin"] =
    "53af18af034de253bac9b08d95c861d5b08a6d46a87ec5c9d8b34577fe48b4ad",
    ["x86_64-apple-darwin"] =
    "15807b2f364aa77636ff87760ab60e12f3fb547022232d54d0334bbf9b3eb2d3",
    ["aarch64-unknown-linux-gnu"] =
    "56246cc19968bbfc32a92a2c7887fa2fd4ba1917976dccb2d0ee3e43468b1b3d",
    ["x86_64_v3-unknown-linux-gnu"] =
    "1ba61dafaaa4889db4f754c9cb16a897d233de473bbc887613fb1b58eab0022c",
    ["x86_64-pc-windows-msvc"] =
    "92d13fdcf8ca8a8c635723397f2824e5c758831f96b7a6a8966d7c2a8a0fe769",
  },
  ["3.13.18+20261215"] = {
    ["aarch64-apple-darwin"] =
    "6ad47cac88184b0b23167ac7554c3a11f73f455c0df8420f4c32ec18a992759a",
    ["x86_64-apple-darwin"] =
    "b6f820dda322f480ac51012a3ea5ae5ea3a6bfb805dcd6869421e18c20d237f9",
    ["aarch64-unknown-linux-gnu"] =
    "ab618cd301e5868469a7226485fb769f8fa87bd5a1c37e45d0b926e01667583a",
    ["x86_64_v3-unknown-linux-gnu"] =
    "e75e81975dd3c4c8e50872a40bf15cdfd9f9a9a24176c438f759c3ba9921d66c",
    ["x86_64-pc-windows-msvc"] =
    "3a46491073f9dfbd0174fc62cba52e0432e17becc531a5cb8e3502e9000540d8",
  },
  ["3.14.11+20261215"] = {
    ["aarch64-apple-darwin"] =
    "3a6941beec77f6dae5163b514498f3e802557e9a19c1147d5c8654a327c7c273",
    ["x86_64-apple-darwin"] =
    "f6096ca557084ef3f7f40ee1b5cf45e4ee0d751c46fd9176404656a0fc68e1d9",
    ["aarch64-unknown-linux-gnu"] =
    "b1fb2a3a790f5d191f94ba59b0a7b53409058e9d87c566d909d3d5104a389bdd",
    ["x86_64_v3-unknown-linux-gnu"] =
    "2184103737c0ebcc62033f6ac737899e0dcc7d975652997526f874b2383dbb66",
    ["x86_64-pc-windows-msvc"] =
    "3b3923367b10bf36a0d0e198ee9e3b350704c317876e62bff2c087d03753acaa",
  },
  ["3.15.3+20261215"] = {
    ["aarch64-apple-darwin"] =
    "51d13719be1159281476524d55993a4a6d96da226a4bf4fe58a1e1113872c5ce",
    ["x86_64-apple-darwin"] =
    "288623d835f9d22a106d1439675cd829d129d2a12b32c74337f6d7ba293bfa8a",
    ["aarch64-unknown-linux-gnu"] =
    "f531e9b2f341b7d1bc31fd9b30a676cf70ba455eb58a3160d0dd65a43f5d97e8",
    ["x86_64_v3-unknown-linux-gnu"] =
    "08357f9e4942c5a0e3cfca75af615c432cf112fa98c86c0694d75ff08adf6033",
    ["x86_64-pc-windows-msvc"] =
    "d64b3e05f44649702cecbf37a698afbe31486a937280c85a230b7acea58584f4",
  },
}
