function DailyJournal()
    local date = os.date("%Y_%m_%d")
    local journal_dir = "~/sync/notes/persoonlijk/journal/"
    vim.cmd("edit" .. journal_dir .. date .. ".md")
end

function ExportPDF()
    local file = vim.fn.expand("%:p")
    local output = vim.fn.expand("%:p:r") .. ".pdf"
    vim.fn.jobstart({ 
        "pandoc",
        "--pdf-engine=xelatex",
        "-V", "geometry:margin=2.5cm",
        "-V", "fontsize=11pt",
        "-V", "linestretch=1.25",
        "-V", "mainfont=Latin Modern Roman",
        "-V", "colorlinks=true",
        "-V", "papersize=a4",
        file, "-o", output
    })
end

function ExportHTML()
    local file = vim.fn.expand("%:p")
    local output = vim.fn.expand("%:p:r") .. ".html"
    vim.fn.jobstart({ 
        "pandoc",
        "--standalone",
        "--highlight-style=pygments",
        file, "-o", output
    })
end

function pasteImage()
    local filename = os.date("%Y-%m-%d_%H-%M-%S") .. ".png"
    local path = "assets/" .. filename

    vim.fn.mkdir("assets", "p")

    vim.system({ "sh", "-c", "wl-paste > " .. vim.fn.shellescape(path) }):wait()

    local row, col = unpack(vim.api.nvim_win_get_cursor(0))
    local text = string.format("![image](%s)", path)

    vim.api.nvim_buf_set_text(0, row - 1, col, row - 1, col, { text })
end


-- for taking notes
function Notes()
    -- options
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.spell = true
    vim.opt_local.colorcolumn = ""
    vim.opt_local.tabstop = 2
    vim.opt_local.shiftwidth = 2

    -- moving up and down wrapped lines
    vim.keymap.set("n", "j", "gj", { buffer = true })
    vim.keymap.set("n", "k", "gk", { buffer = true })

    vim.keymap.set("n", "<leader>nd", "<cmd>lua DailyJournal()<cr>", { buffer = true })
    vim.keymap.set("n", "<leader>nep", "<cmd>lua ExportPDF()<cr>", { buffer = true })
    vim.keymap.set("n", "<leader>neh", "<cmd>lua ExportHTML()<cr>", { buffer = true })
    vim.keymap.set("n", "<leader>i", "<cmd>lua pasteImage()<cr>", { buffer = true })
end

vim.api.nvim_create_autocmd("FileType", {
    pattern = { "markdown", "tex", "typst" },
    callback = Notes
})
