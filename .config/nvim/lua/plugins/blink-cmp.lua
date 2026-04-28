return {
  "saghen/blink.cmp",
  opts = {
    snippets = {
      expand = function(snippet)
        vim.snippet.expand(snippet)
      end,
      active = function(filter)
        if filter and filter.direction then
          return vim.snippet.active({ direction = filter.direction })
        end
        return vim.snippet.active()
      end,
      jump = function(direction)
        vim.snippet.jump(direction)
      end,
    },
    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
      providers = {
        snippets = {
          name = "snippets",
          enabled = true,
          module = "blink.cmp.sources.snippets",
          opts = {
            friendly_snippets = true,
            search_paths = { vim.fn.stdpath("config") .. "/snippets" },
          },
        },
      },
    },
  },
}
