#!/usr/bin/env nu

# Clone the private wallpapers repo into ~/Pictures/wallpapers.
# Safe to re-run: skips when the repo is already there or the folder has files.
def main [] {
  let wallpapers_dir = [$env.HOME Pictures wallpapers] | path join
  if ([$wallpapers_dir .git] | path join | path exists) {
    print "Wallpapers already cloned, skipping"
  } else if ($wallpapers_dir | path exists) and (ls -a $wallpapers_dir | is-not-empty) {
    print $"($wallpapers_dir) exists but is not a git repo, skipping clone"
  } else {
    print "Cloning wallpapers..."
    if (mise x -- gh auth status | complete).exit_code != 0 {
      mise x -- gh auth login
    }
    mise x -- gh repo clone bhishekprajapati/wallpapers $wallpapers_dir
    print "Wallpapers cloned!"
  }
}
