{ ... }:

let
  palette = import ./palette.nix;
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

        highlight Normal guibg=#${palette.base} guifg=#${palette.text}
        highlight NormalNC guibg=#${palette.base} guifg=#${palette.text}
        highlight CursorLine guibg=#${palette.mantle}
        highlight LineNr guibg=#${palette.base} guifg=#${palette.overlay0}
        highlight CursorLineNr guibg=#${palette.mantle} guifg=#${palette.yellow} gui=bold
        highlight SignColumn guibg=#${palette.base}
        highlight Visual guibg=#${palette.surface0}
        highlight Search guibg=#${palette.yellow} guifg=#${palette.base}
        highlight IncSearch guibg=#${palette.peach} guifg=#${palette.base}
        highlight Comment guifg=#${palette.overlay1} gui=italic
        highlight Constant guifg=#${palette.peach}
        highlight String guifg=#${palette.green}
        highlight Identifier guifg=#${palette.text}
        highlight Function guifg=#${palette.blue}
        highlight Statement guifg=#${palette.mauve}
        highlight Keyword guifg=#${palette.mauve}
        highlight Type guifg=#${palette.teal}
        highlight PreProc guifg=#${palette.pink}
        highlight Special guifg=#${palette.pink}
        highlight Error guifg=#${palette.red} guibg=#${palette.base}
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
