local function setup_diagnostics()
	vim.diagnostic.config({
		virtual_text = { prefix = "●" },
		signs = true,
		underline = true,
		update_in_insert = false,
		severity_sort = true,
		float = {
			border = "rounded",
			source = true,
		},
	})
end

local function setup_keymaps()
	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
		callback = function(args)
			local client = vim.lsp.get_client_by_id(args.data.client_id)
			local bufnr = args.buf

			if not client then
				return
			end

			local function map(lhs, rhs, desc)
				vim.keymap.set("n", lhs, rhs, {
					buffer = bufnr,
					desc = "LSP " .. desc,
				})
			end

			local mappings = {
				{
					method = "textDocument/definition",
					lhs = "gd",
					rhs = vim.lsp.buf.definition,
					desc = "Go to definition",
				},
				{
					method = "textDocument/declaration",
					lhs = "gD",
					rhs = vim.lsp.buf.declaration,
					desc = "Go to declaration",
				},
				{
					method = "textDocument/references",
					lhs = "gr",
					rhs = vim.lsp.buf.references,
					desc = "Go to references",
				},
				{
					method = "textDocument/implementation",
					lhs = "gi",
					rhs = vim.lsp.buf.implementation,
					desc = "Go to implementation",
				},
				{
					method = "textDocument/hover",
					lhs = "K",
					rhs = vim.lsp.buf.hover,
					desc = "Hover docs",
				},
				{
					method = "textDocument/rename",
					lhs = "<leader>rn",
					rhs = vim.lsp.buf.rename,
					desc = "Rename",
				},
				{
					method = "textDocument/codeAction",
					lhs = "<leader>ca",
					rhs = vim.lsp.buf.code_action,
					desc = "Code action",
				},
				{
					method = "textDocument/documentSymbol",
					lhs = "<leader>ds",
					rhs = vim.lsp.buf.document_symbol,
					desc = "Document symbols",
				},
			}

			for _, item in ipairs(mappings) do
				if client:supports_method(item.method, bufnr) then
					map(item.lhs, item.rhs, item.desc)
				end
			end

			-- Diagnostic mappings only for actual language servers.
			if client.name ~= "mini.snippets" then
				map("<leader>e", vim.diagnostic.open_float, "Show diagnostic")

				map("]d", function()
					vim.diagnostic.jump({ count = 1, float = true })
				end, "Next diagnostic")

				map("[d", function()
					vim.diagnostic.jump({ count = -1, float = true })
				end, "Previous diagnostic")
			end

			if client:supports_method("textDocument/semanticTokens", bufnr) then
				client.server_capabilities.semanticTokensProvider = nil
			end
		end,
	})
end

local capabilities = require("mini.completion").get_lsp_capabilities()
local servers = require("configs.servers")

setup_diagnostics()
setup_keymaps()

-- Shared settings for every LSP server.
vim.lsp.config("*", {
	capabilities = capabilities,
})

-- Server-specific settings.
for name, config in pairs(servers) do
	vim.lsp.config(name, config)
	vim.lsp.enable(name)
end
