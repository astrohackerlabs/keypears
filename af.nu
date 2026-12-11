# Astrohacker hooks for KeyPears, named in .ahfact.json.
#
#   nu af.nu setup   install the workspace's dependencies from the lockfile
#   nu af.nu check   the complete deterministic suite every change must pass
#
# Astrohacker relies on no CI: `astrohacker check` runs `check` on a job's
# exact head, and a PR can't be marked ready or pass review without it. It
# needs no database, browser, GPU or network beyond the install. The
# Playwright e2e suite (`bun run e2e`, MySQL and the local Caddy topology)
# and pow5-ts's WebGPU browser tests are not part of it; the code and review
# role files say when to run them. There is no deploy hook: nothing here
# contacts production.

def root [] { $env.FILE_PWD }

# Run one step, printing its name and time, and stop the suite on the first
# failure.
def step [name: string, dir: string, cmd: list<string>] {
  print --stderr $"==> ($name)"
  let start = (date now)
  cd (root | path join $dir)
  let result = (run-external ($cmd | first) ...($cmd | skip 1) | complete)
  if $result.exit_code != 0 {
    print --stderr ($result.stdout | lines | last 40 | str join "\n")
    print --stderr ($result.stderr | lines | last 40 | str join "\n")
    error make {msg: $"($name) failed with exit ($result.exit_code)"}
  }
  print --stderr $"    ($name): ((date now) - $start)"
}

def "main setup" [] {
  step 'bun install' '.' [bun install --frozen-lockfile]
}

def "main check" [] {
  let start = (date now)
  main setup
  step 'webapp typecheck' 'webapp' [bun run typecheck]
  step 'webapp lint' 'webapp' [bun run lint]
  step 'webapp format' 'webapp' [bun run format:check]
  step 'webapp unit tests' 'webapp' [bun run test]
  step 'webapp build' 'webapp' [bun run build]
  step 'client typecheck' 'packages/client' [bunx tsc --noEmit -p .]
  step 'pow5-ts typecheck' 'packages/pow5-ts' [bun run typecheck]
  step 'pow5-ts lint' 'packages/pow5-ts' [bun run lint:check]
  step 'passapples build' 'passapples' [bunx astro build]
  step 'lockberries build' 'lockberries' [bunx astro build]
  # The builds must reproduce what's committed (the blog feeds, say).
  cd (root)
  let dirty = (^git status --porcelain | str trim)
  if $dirty != '' {
    print --stderr $dirty
    error make {msg: 'the build changed tracked files: commit the regenerated output'}
  }
  print --stderr $"check passed in ((date now) - $start)"
}

def main [] {
  print 'usage: nu af.nu (setup | check)'
}
