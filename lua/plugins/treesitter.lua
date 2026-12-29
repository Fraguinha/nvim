return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      if vim.fn.isdirectory("/var/run/secrets/kubernetes.io") == 1 then
        opts.ensure_installed = vim.tbl_filter(function(lang)
          return lang ~= "gitcommit"
        end, opts.ensure_installed or {})
      end
    end,
  },
}
