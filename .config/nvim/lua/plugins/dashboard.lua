return {
  "folke/snacks.nvim",
  opts = {
    dashboard = {
      preset = {
        header = [[
__   __ _____    _ _ _             
\ \ / /|  ___|  | (_) |            
 \ V / | |__  __| |_| |_ ___  _ __ 
 /   \ |  __|/ _` | | __/ _ \| '__|
/ /^\ \| |__| (_| | | || (_) | |   
\/   \/\____/\__,_|_|\__\___/|_|   
      ]],
      },
    },
    -- For showing hidden dotfiles
    picker = {
      sources = {
        explorer = {
          hidden = true, -- Show hidden files (dotfiles)
          ignored = true, -- Show git-ignored files (.env, node_modules)
        },
      },
    },
  },
}
