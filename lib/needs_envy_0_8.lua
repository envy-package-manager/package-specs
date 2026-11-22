-- Refuses an envy older than 0.8.0 when a spec loads. Through 0.7, ENV's second
-- argument is the consumer's root, not a state dir under it, so a spec here would make
-- the project itself GOPATH or CARGO_HOME. envy.toml is the probe: it shipped in 0.8.0,
-- and envy offers no version to compare.
return function(identity)
  if not envy.toml then error(identity .. " needs envy 0.8.0 or newer", 0) end
end
