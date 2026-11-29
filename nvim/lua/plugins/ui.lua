return {
  -- ==========================================
  -- LUALINE: CLEAN TRANSPARENT STATUSLINE
  -- ==========================================
  {
    "nvim-lualine/lualine.nvim",

    opts = function(_, opts)
      local mocha = require("catppuccin.palettes").get_palette("mocha")
      local blue = "#89B4FA"
      local none = "NONE"

      -- Custom transparent statusline theme
      local function make_theme()
        return {
          a = {
            fg = mocha.base,
            bg = blue,
            gui = "bold",
          },
          b = {
            fg = blue,
            bg = none,
          },
          c = {
            fg = mocha.text,
            bg = none,
          },
          x = {
            fg = mocha.subtext1,
            bg = none,
          },
          y = {
            fg = mocha.subtext1,
            bg = none,
          },
          z = {
            fg = mocha.text,
            bg = none,
          },
        }
      end

      local theme = {
        normal = make_theme(),
        insert = make_theme(),
        visual = make_theme(),
        replace = make_theme(),
        command = make_theme(),
        terminal = make_theme(),

        inactive = {
          a = { fg = mocha.overlay0, bg = none },
          b = { fg = mocha.overlay0, bg = none },
          c = { fg = mocha.overlay0, bg = none },
          x = { fg = mocha.overlay0, bg = none },
          y = { fg = mocha.overlay0, bg = none },
          z = { fg = mocha.overlay0, bg = none },
        },
      }

      opts.options = vim.tbl_deep_extend("force", opts.options or {}, {
        theme = theme,
        globalstatus = true,
        component_separators = "",
        section_separators = "",
        always_divide_middle = false,
      })

      -- Left side
      opts.sections = {
        lualine_a = {
          {
            "mode",
            fmt = function(str)
              return " " .. str .. " "
            end,
          },
        },

        lualine_b = {
          {
            "branch",
            icon = "",
            color = { fg = blue, bg = none },
          },
        },

        lualine_c = {
          {
            "filename",
            path = 1,
            symbols = {
              modified = " ●",
              readonly = " 󰌾",
              unnamed = "[No Name]",
            },
          },
        },

        -- Right side
        lualine_x = {
          {
            "diagnostics",
            symbols = {
              error = " ",
              warn = " ",
              info = " ",
              hint = "󰌵 ",
            },
          },
        },

        lualine_y = {
          {
            "filetype",
            icon_only = false,
            colored = false,
          },
        },

        lualine_z = {
          "location",
          "progress",
        },
      }

      opts.inactive_sections = {
        lualine_a = {},
        lualine_b = {},
        lualine_c = {
          { "filename", path = 1 },
        },
        lualine_x = {},
        lualine_y = {},
        lualine_z = {},
      }

      return opts
    end,
  },

  -- ==========================================
  -- BUFFERLINE: TRANSPARENT FILE TABS
  -- ==========================================
  {
    "akinsho/bufferline.nvim",

    opts = function(_, opts)
      local blue = "#89B4FA"

      opts.options = vim.tbl_deep_extend("force", opts.options or {}, {
        mode = "buffers",
        numbers = "none",

        separator_style = "thin",

        indicator = {
          style = "underline",
        },

        show_buffer_close_icons = false,
        show_close_icon = false,

        always_show_bufferline = true,

        max_name_length = 24,
        truncate_names = true,
      })

      -- Catppuccin's native transparent bufferline theme
      opts.highlights = require("catppuccin.special.bufferline").get_theme({
        custom = {
          all = {
            fill = {
              bg = "NONE",
            },

            background = {
              bg = "NONE",
            },

            buffer_visible = {
              bg = "NONE",
            },

            buffer_selected = {
              fg = blue,
              bg = "NONE",
              bold = true,
            },

            separator = {
              bg = "NONE",
            },

            separator_visible = {
              bg = "NONE",
            },

            separator_selected = {
              fg = blue,
              bg = "NONE",
            },

            indicator_selected = {
              fg = blue,
              bg = "NONE",
            },

            modified = {
              fg = blue,
              bg = "NONE",
            },

            modified_visible = {
              fg = blue,
              bg = "NONE",
            },

            modified_selected = {
              fg = blue,
              bg = "NONE",
            },
          },
        },
      })

      return opts
    end,
  },
}
