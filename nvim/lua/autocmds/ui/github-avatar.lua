local image_id = 0x6a1b2c
local cols = 2
local cache = vim.fn.stdpath("cache") .. "/github-avatar.png"
local placeholder = "\u{10EEEE}\u{0305}\u{0305}\u{10EEEE}\u{0305}\u{030D}"
local ready = false
local hl_set = false

local function supported()
  return vim.env.KITTY_WINDOW_ID ~= nil
    and vim.env.TMUX == nil
    and vim.fn.executable("gh") == 1
    and vim.fn.executable("curl") == 1
    and vim.fn.executable("magick") == 1
end

local function transmit()
  vim.api.nvim_ui_send(
    ("\27_Ga=T,U=1,q=2,f=100,t=f,i=%d,c=%d,r=1;%s\27\\"):format(
      image_id,
      cols,
      vim.base64.encode(cache)
    )
  )
  ready = true
  vim.cmd.redrawstatus()
end

local function fetch()
  local raw = cache .. ".raw"
  vim.system(
    { "gh", "api", "user", "--jq", ".avatar_url" },
    { text = true },
    function(user)
      if user.code ~= 0 or vim.trim(user.stdout) == "" then
        return
      end
      local url = vim.trim(user.stdout) .. "&s=128"
      vim.system({ "curl", "-fsSL", "-o", raw, url }, {}, function(download)
        if download.code ~= 0 then
          return
        end
        vim.system({
          "magick",
          raw,
          "-resize",
          "128x128^",
          "-gravity",
          "center",
          "-extent",
          "128x128",
          "(",
          "-size",
          "128x128",
          "xc:black",
          "-fill",
          "white",
          "-draw",
          "circle 63.5,63.5 63.5,0",
          ")",
          "-alpha",
          "off",
          "-compose",
          "CopyOpacity",
          "-composite",
          "PNG32:" .. cache,
        }, {}, function(round)
          os.remove(raw)
          if round.code == 0 then
            vim.schedule(transmit)
          end
        end)
      end)
    end
  )
end

function GithubAvatarStatus()
  if not ready then
    return ""
  end
  if not hl_set then
    local hl = vim.api.nvim_get_hl(0, { name = "StatusLine", link = false })
    hl.fg = image_id
    vim.api.nvim_set_hl(0, "StatusGithubAvatar", hl)
    hl_set = true
  end
  return "%#StatusGithubAvatar#" .. placeholder .. "%* "
end

local group = vim.api.nvim_create_augroup("GithubAvatar", { clear = true })

vim.api.nvim_create_autocmd("ColorScheme", {
  group = group,
  callback = function()
    hl_set = false
  end,
})

vim.api.nvim_create_autocmd("UIEnter", {
  group = group,
  once = true,
  callback = function()
    if not supported() then
      return
    end
    if vim.uv.fs_stat(cache) then
      transmit()
    else
      fetch()
    end
  end,
})
