return {
  "iamcco/markdown-preview.nvim",
  cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
  ft = { "markdown" },
  build = "cd app && yarn install",
  config = function()
    if is_macos then
      vim.cmd [[
        function! OpenMarkdownPreview(url)
        execute "silent ! open -a Google\ Chrome -n --args --new-window " . a:url
        endfunction
      ]]
    else
      vim.cmd [[
        function! OpenMarkdownPreview(url)
        execute "silent !brave --app=" . a:url
        endfunction
      ]]
    end

    vim.g.mkdp_browserfunc = "OpenMarkdownPreview"
    vim.g.mkdp_filetypes = { "markdown" }
    local default_css = vim.fn.stdpath( "data" ) .. "/lazy/markdown-preview.nvim/app/_static/markdown.css"
    local merged_css = vim.fn.stdpath( "cache" ) .. "/mkdp.css"

    vim.api.nvim_create_autocmd( { "BufEnter", "BufWritePost" }, {
      pattern = "*.md",
      callback = function( ev )
        local css = vim.fn.fnamemodify( ev.file, ":p:r" ) .. ".css"
        if vim.fn.filereadable( css ) == 0 then
          vim.g.mkdp_markdown_css = ""
          return
        end
        local lines = vim.fn.readfile( default_css )
        vim.list_extend( lines, vim.fn.readfile( css ) )
        vim.fn.writefile( lines, merged_css )
        vim.g.mkdp_markdown_css = merged_css
      end,
    } )
  end
}
