-- Test autopairs.
--
-- To run:
-- nvim -c 'lua require("test_autopairs").test_suite()'

local M = {}

--- Run one test.
function M.test(input_before, input_after, keypresses, expected)
    -- write input
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { input_before .. input_after })
    -- set cursor
    vim.api.nvim_win_set_cursor( 0, { 1, input_before:len() } )
    local enter_insert_command = 'i'
    if input_after:len() == 0 then
        enter_insert_command = 'a'
    end
    -- run test (enter insert mode first)
    vim.api.nvim_feedkeys(enter_insert_command .. keypresses, "xt", false)
    local line = vim.api.nvim_get_current_line()
    if line != expected then
        error("got " .. line .. " instead of " .. expected)
    end
end

function M.test_suite()
    -- New plain text buffer.
    vim.cmd.new()

    -- BRACKETS

    -- assumption: (), {}, [] all behave the same.
    -- wlog, use ()

    -- should trigger:
    M.test("", "", "(", "()")
    M.test(" ", " ", "(", " () ")
    M.test("func_name", "", "(", "func_name()") -- function call
    M.test("func_name", " ", "(", "func_name() ")
    M.test("arr", "", "[", "arr[]") -- array index
    M.test("arr", " ", "[", "arr[] ") -- array index
    M.test("(", ")", "(", "(())")
    M.test("[", "]", "(", "[()]")
    M.test("{", "}", "(", "{()}")
    M.test("", ",", "(", "(),")
    M.test("", ".", "(", "().")  -- parenthesis in prose
    M.test("", ";", "(", "();")
    -- should not trigger:
    M.test("", "())", "(", "(())")  -- completing a bracket; should not do ()())
    M.test("", "abcd)", "(", "(abcd)")  -- completing a bracket; should not do ()abcd)
    M.test("", "1234)", "(", "(1234)")
    M.test("", "'')", "(", "('')")
    M.test("\\", "", "(", "\\(")  -- escaped bracket


    -- QUOTES
    -- should trigger:
    M.test("", "", "'", "''")
    M.test("(", ")", "'", "('')")
    -- should not trigger:
    M.test("", "abcd'", "'", "'abcd'")
    M.test("'abcd", "", "'", "'abcd'")
    M.test("\\", "", "'", "\\'")
    M.test("\\", "", "'", "\\'")

    -- ANGLE BRACKETS
    -- should trigger:
    M.test("Arc", "", "<", "Arc<>")
    -- should not trigger:
    M.test("1 ", " 3", "<", "1 < 3")  -- less than
    M.test("var ", " 3", "<", "var < 3")
    M.test("vector", "int>", "<", "vector<int>")
    -- closing:
    M.test("<", ">", ">", "<>")

    vim.cmd[[q!]]

    -- TYPST
    vim.cmd.new("test.typ")

    M.test("", "/", "(", "()/")  -- fraction
    M.test("/", "", "(", "/()")
    M.test("", "`", "(", "()`")  -- end of inline code block
    M.test("", "", "$", "$$") -- math block

    -- $ should not trigger:
    M.test("$x$", "", "'s", "$x$'s") -- possessive 's
    M.test("$abcd", "", "$", "$abcd$")
    M.test("", "abcd$", "$", "$abcd$")
    M.test("$1234", "", "$", "$1234$")
    M.test("", "1234$", "$", "$1234$")
    M.test("", "^2", "(", "()^2") -- bracket before superscript

    vim.cmd[[q!]]

    print("Test suite passed")
end

return M
