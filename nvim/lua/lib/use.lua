---@param path string
local function is_dir(path)
  local stat = vim.uv.fs_stat(path)
  return stat ~= nil and stat.type == "directory"
end

---@param dir string
return function(dir)
  local config_path = vim.fn.stdpath("config")
  local root = vim.fs.joinpath(config_path, "lua", dir)

  if not is_dir(root) then
    error("use: not a directory: " .. root)
  end

  for filepath, filetype in vim.fs.dir(root) do
    if filetype == "file" and vim.fs.ext(filepath) == "lua" then
      local filename = filepath:sub(1, #filepath - 4)
      local modname = dir:gsub("/", ".") .. "." .. filename
      require(modname)
    end
  end
end
