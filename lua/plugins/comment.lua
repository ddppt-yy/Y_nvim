return {
    "numToStr/Comment.nvim",
    -- event = "VeryLazy",  -- 延迟加载
    event = { "BufReadPost", "BufNewFile" }, -- 文件打开时加载
    config = function()
        -- 需要自定义注释符号的文件类型 -> 注释格式
        local comment_map = {
            sh = "# %s",
            csh = "# %s",
            zsh = "# %s",
            bash = "# %s",
            ksh = "# %s",
            tcsh = "# %s",
        }

        require("Comment").setup({
            pre_hook = function(ctx)
                local ft = vim.bo.filetype
                return comment_map[ft]
            end,
            toggler = {
                ---Line-comment toggle keymap
                -- line = '<c-_>',
                line = "<leader>cc",
            },
        })
    end,
}
