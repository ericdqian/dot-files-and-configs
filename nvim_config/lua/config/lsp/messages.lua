local M = {}

local full_lsp_messages = {}
local MAX_KEPT_LSP_MESSAGES = 50

-- Replaces vim.notify for the whole session, so it lives in setup code. Neovim's
-- LSP handlers report server errors through vim.notify with full stack traces,
-- and a message taller or wider than the command line forces a hit-enter
-- prompt. Messages from those handlers become one line; :LspMessages shows the
-- full text.
function M.install_one_line_lsp_notifications()
    local original_notify = vim.notify
    vim.notify = function(message, level, opts)
        if not M.is_from_lsp_handlers(debug.getinfo(2, "S")) then
            return original_notify(message, level, opts)
        end
        table.insert(full_lsp_messages, message)
        if #full_lsp_messages > MAX_KEPT_LSP_MESSAGES then
            table.remove(full_lsp_messages, 1)
        end
        return original_notify(M.one_line_summary(message, vim.v.echospace), level, opts)
    end

    vim.api.nvim_create_user_command("LspMessages", M.open_full_lsp_messages, {
        desc = "Show full LSP messages that were shortened to one line",
    })
end

function M.is_from_lsp_handlers(caller_info)
    return caller_info ~= nil and caller_info.source:find("vim/lsp/handlers%.lua$") ~= nil
end

function M.one_line_summary(message, available_width)
    local suffix = " (:LspMessages)"
    local first_line = vim.split(message, "\n", { plain = true })[1]
    local summary_width = math.max(available_width - #suffix - 1, 20)
    if #message <= available_width and first_line == message then
        return message
    end
    return vim.fn.strcharpart(first_line, 0, summary_width) .. "…" .. suffix
end

function M.open_full_lsp_messages()
    local lines = {}
    for _, message in ipairs(full_lsp_messages) do
        vim.list_extend(lines, vim.split(message, "\n", { plain = true }))
        table.insert(lines, "")
    end
    vim.cmd("botright new")
    local buffer = vim.api.nvim_get_current_buf()
    vim.bo[buffer].buftype = "nofile"
    vim.bo[buffer].bufhidden = "wipe"
    vim.api.nvim_buf_set_lines(buffer, 0, -1, false, lines)
    vim.bo[buffer].modifiable = false
end

return M
