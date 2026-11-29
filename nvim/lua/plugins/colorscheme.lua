return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    lazy = false,

    opts = {
      flavour = "mocha",

      -- Fully transparent editor background
      transparent_background = true,

      -- Transparent floating windows and menus
      float = {
        transparent = true,
        solid = false,
      },

      -- Blue accent
      color_overrides = {
        mocha = {
          mauve = "#89B4FA",
        },
      },

      -- Plugin integrations
      auto_integrations = true,

      integrations = {
        snacks = {
          enabled = true,
        },
      },
    },
  },

  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = vim.fn.has("nvim-0.12") == 1 and "catppuccin-nvim" or "catppuccin",
    },
  },
}
