--- @class my.motion.NORMAL
local M = {}

function M.first() end
function M.last() end
function M.last_non_blank() end
function M.first_non_blank() end

function M.backward_word_start() end
function M.backward_word_end() end
function M.forward_word_start() end
function M.forward_word_end() end
function M.backward_WORD_start() end
function M.backward_WORD_end() end
function M.forward_WORD_start() end
function M.forward_WORD_end() end
function M.test()
  vim.print("test")
end

return M
