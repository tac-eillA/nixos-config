{ ... }:

let
  theme = import ../../lib/theme.nix;
  p = theme.palette;
in
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;

    initLua = ''
      vim.g.mapleader = " "

      local opt = vim.opt
      opt.number = true
      opt.relativenumber = true
      opt.termguicolors = true
      opt.cursorline = true
      opt.expandtab = true
      opt.shiftwidth = 2
      opt.tabstop = 2
      opt.ignorecase = true
      opt.smartcase = true
      opt.clipboard = "unnamedplus"

      vim.cmd([[
        highlight clear
        syntax reset
        set background=dark
        let g:colors_name = "oled"

        highlight Normal guibg=#${p.base} guifg=#${p.text}
        highlight NormalNC guibg=#${p.base} guifg=#${p.text}
        highlight CursorLine guibg=#${p.mantle}
        highlight LineNr guibg=#${p.base} guifg=#${p.overlay0}
        highlight CursorLineNr guibg=#${p.mantle} guifg=#${p.yellow} gui=bold
        highlight SignColumn guibg=#${p.base}
        highlight Visual guibg=#${p.surface0}
        highlight Search guibg=#${p.yellow} guifg=#${p.base}
        highlight IncSearch guibg=#${p.peach} guifg=#${p.base}
        highlight Comment guifg=#${p.overlay1} gui=italic
        highlight Constant guifg=#${p.peach}
        highlight String guifg=#${p.green}
        highlight Identifier guifg=#${p.text}
        highlight Function guifg=#${p.blue}
        highlight Statement guifg=#${p.mauve}
        highlight Keyword guifg=#${p.mauve}
        highlight Type guifg=#${p.teal}
        highlight PreProc guifg=#${p.pink}
        highlight Special guifg=#${p.pink}
        highlight Error guifg=#${p.red} guibg=#${p.base}
      ]])

      local map = vim.keymap.set
      map("n", "<leader>w", "<cmd>write<cr>", { desc = "Save" })
      map("n", "<leader>q", "<cmd>nohlsearch<cr>", { desc = "Clear search" })

      vim.lsp.config("rust_analyzer", {
        cmd = { "rust-analyzer" },
        filetypes = { "rust" },
        root_markers = { "Cargo.toml", "rust-project.json", ".git" },
        settings = {
          ["rust-analyzer"] = {
            check = {
              command = "clippy",
            },
          },
        },
      })
      vim.lsp.enable("rust_analyzer")

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client and client.name == "rust_analyzer" then
            map("n", "<leader>f", vim.lsp.buf.format, {
              buffer = args.buf,
              desc = "Format Rust buffer",
            })
          end
        end,
      })
    '';
  };
}
