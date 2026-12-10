-- HTTP client for IntelliJ-style .http files (http-client.env.json, JS response handlers, chaining).
-- Requests run through kulala-core, a closed-source binary that kulala downloads on first use and that
-- needs a license token (stored in ~/.local/share/kulala-core, or set KULALA_CORE_LICENSE_TOKEN). `:checkhealth kulala`.
local http_fts = { 'http', 'rest' }

require('kulala').setup {
  -- Built-in maps under <leader>R: s send, a send all, r replay, n/p next/prev request, e environment,
  -- c copy as cURL, C paste from cURL, i inspect, f find request, b scratchpad, o open, q close.
  -- Most are set only in http/rest buffers; <CR> there sends the request under the cursor.
  global_keymaps = true,
  global_keymaps_prefix = '<leader>R',

  -- In the response window: Tab/S-Tab switch panes (body, headers, verbose, …) instead of the default
  -- <C-h>/<C-l>, which would shadow smart-splits window navigation. `?` lists all response window keys.
  kulala_keymaps = {
    ['Previous tab'] = {
      '<S-Tab>',
      function()
        require('kulala.ui').show_previous_tab()
      end,
    },
    ['Next tab'] = {
      '<Tab>',
      function()
        require('kulala.ui').show_next_tab()
      end,
    },
  },
}

-- Kulala's buffer-local maps are (re)set on every BufEnter/FileType; keep which-key's <Space> trigger in front
-- of them (see plugins/which-key.lua). Registered after setup(), so this runs after kulala's own autocmds.
vim.api.nvim_create_autocmd({ 'BufEnter', 'FileType' }, {
  group = vim.api.nvim_create_augroup('custom-kulala-which-key', { clear = true }),
  desc = 'Keep which-key triggers ahead of kulala maps',
  callback = function(ev)
    if vim.list_contains(http_fts, vim.bo[ev.buf].filetype) then
      _G.WhichKeyRefresh(ev.buf)
    end
  end,
})

-- This module runs after the first paint, so files opened from the command line missed kulala's keymap
-- autocmds: catch those buffers up.
for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  if vim.api.nvim_buf_is_loaded(buf) and vim.list_contains(http_fts, vim.bo[buf].filetype) then
    vim.api.nvim_exec_autocmds('BufEnter', { buffer = buf, modeline = false })
  end
end
