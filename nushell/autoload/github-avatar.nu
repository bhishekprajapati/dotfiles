let image_id = 0x6a1b2c
let cache = $env.HOME | path join ".cache/nvim/github-avatar.png"

let supported = (
  ($env.KITTY_WINDOW_ID? | is-not-empty)
  and ($env.TMUX? | is-empty)
  and ([gh curl magick] | all {|bin| which $bin | is-not-empty })
)

if $supported and not ($cache | path exists) {
  try {
    let url = (^gh api user --jq .avatar_url | str trim) + "&s=128"
    let raw = $cache + ".raw"
    mkdir ($cache | path dirname)
    ^curl -fsSL -o $raw $url
    (
      ^magick $raw -resize 128x128^ -gravity center -extent 128x128
      "(" -size 128x128 xc:black -fill white -draw "circle 63.5,63.5 63.5,0" ")"
      -alpha off -compose CopyOpacity -composite $"PNG32:($cache)"
    )
    rm -f $raw
  }
}

if $supported and ($cache | path exists) {
  let payload = $cache | encode base64
  print -n $"\e_Ga=T,U=1,q=2,f=100,t=f,i=($image_id),c=2,r=1;($payload)\e\\"
  $env.GITHUB_AVATAR = "\u{10EEEE}\u{0305}\u{0305}\u{10EEEE}\u{0305}\u{030D}"
} else {
  hide-env -i GITHUB_AVATAR
}
