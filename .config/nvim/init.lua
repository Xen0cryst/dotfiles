-- Use system Python on Arch unless overridden.
vim.g.python3_host_prog = vim.env.PYTHON3_HOST_PROG or "python3"
vim.g.loaded_python_provider = 0
-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")
