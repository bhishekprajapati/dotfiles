$env.EDITOR = "nvim"
$env.config.show_banner = false
$env.config.edit_mode = "vi"
$env.config.history.path = $env.XDG_STATE_HOME? | default ($env.HOME | path join ".local/state") | path join "nushell/history.txt"
$env.path = $env.PATH | append ($env.HOME | path join ".local/bin")
$env.path = $env.path | prepend ($env.HOME | path join "bin")
$env.DOCKER_HOST = $"unix://($env.XDG_RUNTIME_DIR)/docker.sock"

# Tool init scripts embed machine-specific binary paths, so generate them per
# machine into the vendor autoload dir (sourced after config.nu) instead of
# committing them. Regenerate when missing or after mise.lock changes.
let autoload_dir = $nu.data-dir | path join "vendor/autoload"
let mise_lock = $nu.default-config-dir | path join "../mise/mise.lock"
mkdir $autoload_dir
for tool in [
  {
    name: "mise"
    init: {|| ^mise activate nu }
  }
  {
    name: "starship"
    init: {|| ^mise x -- starship init nu }
  }
  {
    name: "zoxide"
    init: {|| ^mise x -- zoxide init nushell }
  }
] {
  let file = $autoload_dir | path join $"($tool.name).nu"
  let stale = not ($file | path exists) or (
    ($mise_lock | path exists) and (ls $mise_lock).0.modified > (ls $file).0.modified
  )
  if $stale {
    do $tool.init | save -f $file
  }
}
