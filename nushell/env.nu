$env.EDITOR = "nvim"
$env.config.show_banner = false
$env.config.edit_mode = "vi"
$env.config.history.path = $env.XDG_STATE_HOME? | default ($env.HOME | path join ".local/state") | path join "nushell/history.txt"
$env.path = $env.PATH | append ($env.HOME | path join ".local/bin")
$env.DOCKER_HOST = $"unix://($env.XDG_RUNTIME_DIR)/docker.sock"

# Tool init scripts embed machine-specific binary paths, so generate them per
# machine into the vendor autoload dir (sourced after config.nu) instead of
# committing them. Regenerate when missing, empty, or mise moves or changes.
let autoload_dir = $nu.data-dir | path join "vendor/autoload"
let mise_lock = $nu.default-config-dir | path join "../mise/mise.lock"
let mise_bin = which mise | get 0.path
let mise_hook = $autoload_dir | path join "mise.nu"
let mise_moved = not ($mise_hook | path exists) or not (open --raw $mise_hook | str contains $mise_bin)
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
  let stale = $mise_moved or not ($file | path exists) or (ls $file).0.size == 0b or (
    [$mise_lock $mise_bin] | any {|dep| ($dep | path exists) and (ls $dep).0.modified > (ls $file).0.modified }
  )
  if $stale {
    do $tool.init | save -f $file
  }
}
