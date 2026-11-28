local home = vim.fn.expand('~')
local root = home .. '/projetos/vizzypy'
local py = root .. '/.venv/bin/python'
local script = root .. '/VizzyPy.py'

-- LSP
vim.lsp.config('vizzy', {
  cmd = { py, root .. '/vizzy_lsp.py' },
  filetypes = { 'vizzy' },
  root_dir = function(bufnr, on_dir)
    on_dir(vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ':p:h'))
  end,
})
vim.lsp.enable('vizzy')

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client.name == 'vizzy' then
      vim.bo[args.buf].completeopt = 'menu,menuone,noinsert,noselect'
      vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = false })
    end
  end,
})

-- F5 envia para a peça salva, F7 grava o XML
local function run(extra_args, title)
  vim.cmd('write')
  local file = vim.api.nvim_buf_get_name(0)
  local cmd = { py, script, file }
  vim.list_extend(cmd, extra_args)
  local out = vim.fn.system(cmd)
  local ok = vim.v.shell_error == 0
  vim.notify(vim.trim(out), ok and vim.log.levels.INFO or vim.log.levels.ERROR,
    { title = title })
end

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'vizzy',
  callback = function(args)
    vim.keymap.set('n', '<F6>', function() run({ '--send' }, 'VizzyPy: send') end,
      { buffer = args.buf, desc = 'Send program to the selected part' })
    vim.keymap.set('n', '<F7>', function() run({}, 'VizzyPy: save XML') end,
      { buffer = args.buf, desc = 'Save program as XML' })
  end,
})
