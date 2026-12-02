-- NixOS has no /usr/include: libc and libstdc++ headers are only found through
-- Nix's compiler wrappers. Mason's prebuilt clangd looks in /usr/include and
-- reports "'stdio.h' file not found"; the clangd from Nix (clang-tools) is
-- wrapped with the right include paths. So on NixOS use that one, and keep
-- Mason's clangd everywhere else.
local is_nixos = vim.fn.filereadable("/etc/NIXOS") == 1

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        clangd = {
          mason = not is_nixos,
        },
      },
    },
  },

  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      if is_nixos then
        opts.ensure_installed = vim.tbl_filter(function(pkg)
          return pkg ~= "clangd"
        end, opts.ensure_installed or {})
      end
    end,
  },
}
