--- @param opts table Arguments to |nvim_cmd()|
local function cmd(opts)
  local ok, err = pcall(vim.api.nvim_cmd, opts, {})
  if not ok then
    vim.api.nvim_echo({ { err:sub(#'Vim:' + 1) } }, true, { err = true })
  end
end

vim.keymap.set('n', '<C-Enter>', 'o<Esc>', { desc = 'Add new line' })
vim.keymap.set('i', '<C-Enter>', '<Esc>o', { desc = 'Add new line' })


--  buffers navigation
vim.keymap.set('n', '[b', function()
  cmd { cmd = 'bprevious', count = vim.v.count1 }
end, { desc = ':bprevious' })

vim.keymap.set('n', ']b', function()
 cmd { cmd = 'bnext', count = vim.v.count1 }
end, { desc = ':bnext' })

-- mac os x cmd/opt motions compatible with my iterm2 settings
vim.api.nvim_set_keymap('i', '<Find>', '<C-\\><C-O>0', { noremap = true, silent = true })
vim.api.nvim_set_keymap('i', '<Select>', '<C-\\><C-O>$', { noremap = true, silent = true })
vim.api.nvim_set_keymap('i', '<M-b>', '<C-\\><C-O>b', { noremap = true, silent = true })
vim.api.nvim_set_keymap('i', '<M-f>', '<C-\\><C-O>w', { noremap = true, silent = true })

vim.keymap.set('n', '<leader>tl', function()
  if vim.bo.filetype ~= 'markdown' then
    vim.diagnostic.enable(not vim.diagnostic.is_enabled())
    return
  end
  if vim.bo.buftype ~= '' or not vim.bo.modifiable then
    return
  end

  local bufnr = vim.api.nvim_get_current_buf()
  local lint = require 'lint'
  local enabled = not vim.b.markdown_checks_enabled
  vim.b.markdown_checks_enabled = enabled

  local lint_ns = lint.get_namespace('markdownlint')
  vim.diagnostic.reset(lint_ns, bufnr)
  vim.diagnostic.enable(enabled, { bufnr = bufnr, ns_id = lint_ns })

  if enabled then
    lint.try_lint('markdownlint')
    local config = vim.deepcopy(vim.lsp.config.codebook)
    config.root_dir = vim.fs.root(bufnr, config.root_markers)
    local id = vim.lsp.start(config, { bufnr = bufnr })
    if id then
      vim.diagnostic.enable(true, { bufnr = bufnr, ns_id = vim.lsp.diagnostic.get_namespace(id) })
    end
  else
    for _, client in ipairs(vim.lsp.get_clients { name = 'codebook', bufnr = bufnr, _uninitialized = true }) do
      vim.diagnostic.enable(false, { bufnr = bufnr, ns_id = vim.lsp.diagnostic.get_namespace(client.id) })
      vim.lsp.buf_detach_client(bufnr, client.id)
      if not next(client.attached_buffers) then
        client:stop()
      end
    end
  end
end, { desc = '[T]oggle [L]inter' })

vim.keymap.set('n', '<leader>pal', '<cmd>LlamaToggle<CR>', { desc = '[P]lugins [A]I [L]lama toggle' })
