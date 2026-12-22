local Methods = vim.lsp.protocol.Methods

local callbacks = {
  [Methods.textDocument_documentSymbol] = function(args, client)
    my.keymap.set("n", "<leader>ds", function()
      vim.lsp.buf.document_symbol()
    end, {
      buf = args.buf,
      desc = "LSP Document Symbol",
    })
  end,
  [Methods.textDocument_codeAction] = function(args, client)
    my.keymap.set("n", "<leader>C", function()
      vim.lsp.codelens.enable(not vim.lsp.codelens.is_enabled())
    end, {
      buf = args.buf,
      desc = "Toggle codelens",
    })
    -- local group = vim.api.nvim_create_augroup("LspCodeLens" .. args.buf, { clear = true })
    -- vim.api.nvim_create_autocmd("CursorHold", {
    --   group = group,
    --   buffer = args.buf,
    --   callback = function()
    --     vim.lsp.codelens.enable(true, { bufnr = args.buf })
    --   end,
    -- })
    -- vim.api.nvim_create_autocmd({ "CursorMoved", "InsertLeave" }, {
    --   group = group,
    --   buffer = args.buf,
    --   callback = function()
    --     vim.lsp.codelens.enable(false, { bufnr = args.buf })
    --   end,
    -- })
  end,
  [Methods.textDocument_documentHighlight] = function()
    -- local group = vim.api.nvim_create_augroup("document-highlight", { clear = false })
    -- vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI", "InsertLeave" }, {
    --   group = group,
    --   buffer = args.buf,
    --   callback = vim.lsp.buf.document_highlight,
    -- })
    -- vim.api.nvim_create_autocmd({ "CursorMoved", "InsertEnter" }, {
    --   group = group,
    --   buffer = args.buf,
    --   callback = vim.lsp.buf.clear_references,
    -- })
  end,
  [Methods.textDocument_inlayHint] = function(args)
    my.keymap.set("n", "<leader>hi", function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({}))
    end, {
      buf = args.buf,
      desc = "Toggle inlay hint",
    })
  end,
  [Methods.callHierarchy_incomingCalls] = function(args)
    my.keymap.set("n", "<leader>ic", function()
      vim.lsp.buf.incoming_calls()
    end, {
      buf = args.buf,
      desc = "Lists all the call sites of the symbol under the cursor in the |quickfix| window.",
    })
  end,
  [Methods.textDocument_selectionRange] = function(args)
    my.keymap.set("x", "er", function()
      vim.lsp.buf.selection_range(vim.v.count1)
    end, {
      buf = args.buf,
      desc = "Perform an incremental selection at the cursor position based on ranges given by the LSP.",
    })
  end,
  [Methods.callHierarchy_outgoingCalls] = function(args)
    my.keymap.set("n", "<leader>oc", function()
      vim.lsp.buf.incoming_calls()
    end, {
      buf = args.buf,
      desc = "Lists all the items that are called by the symbol under the cursor in the |quickfix| window.",
    })
  end,
  [Methods.textDocument_documentColor] = function()
    vim.lsp.document_color.enable(true, nil, { style = "virtual" })
  end,
  [Methods.textDocument_linkedEditingRange] = function(client)
    vim.lsp.linked_editing_range.enable(true, { client_id = client.id })
  end,
  [Methods.textDocument_definition] = function(args)
    my.keymaps.set({
      ["gd"] = {
        function()
          vim.opt.switchbuf = "uselast"
          vim.lsp.buf.definition()
        end,
        "n",
        desc = "Goto Lsp definition",
        buf = args.buf,
      },
      ["<tab>gd"] = {
        function()
          vim.opt.switchbuf = "newtab"
          vim.lsp.buf.definition()
        end,
        "n",
        desc = "Goto Lsp definition(New Tab)",
        buf = args.buf,
      },
      ["ad"] = {
        function()
          vim.opt.switchbuf = "vsplit"
          vim.lsp.buf.definition()
        end,
        "n",
        desc = "Goto Lsp definition(vsplit)",
        buf = args.buf,
      },
      -- ["sd"] = {
      --   function()
      --     vim.opt.switchbuf = "split"
      --     vim.lsp.buf.definition()
      --   end,
      --   "n",
      --   desc = "Goto Lsp definition(vsplit)",
      --   buf = args.buf,
      -- },
    })
  end,
  [Methods.textDocument_typeDefinition] = function()
    -- ["gy"] = {
    --   function()
    --     vim.lsp.buf.type_definition()
    --   end,
    --   "n",
    --   desc = "Got Lsp type definition",
    --   buf = args.buf,
    -- },
  end,
  [Methods.textDocument_hover] = function(args)
    my.keymap.set("n", "<leader>k", function()
      vim.lsp.buf.hover({ border = "single", wrap = true })
    end, {
      buf = args.buf,
      desc = "[LSP]: hover",
    })
  end,
  [Methods.textDocument_signatureHelp] = function(args)
    my.keymap.set("n", "gs", function()
      vim.lsp.buf.signature_help()
    end, {
      buf = args.buf,
      desc = "[LSP]: signature help",
    })
  end,
}

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("my.lsp", {}),
  callback = function(args)
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
    for method, callback in pairs(callbacks) do
      if client:supports_method(method) then
        callback(args, client)
      end
    end
  end,
})

vim.lsp.enable("lua_ls")
vim.lsp.enable("clangd")
vim.lsp.enable("ts_ls")
