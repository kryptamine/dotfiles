function lsp-update --description "Update every LSP server and formatter nvim uses"
    # The servers dot_Brewfile installs for dot_config/nvim/lsp.
    brew upgrade lua-language-server ruff stylua terraform-ls
    go install golang.org/x/tools/gopls@latest
    go install github.com/terraform-linters/tflint@latest
    # rust-analyzer is a component of the toolchain.
    command -q rustup; and rustup update
    # The node-based ones.
    npm update --prefix ~/.local/share/nvim/lsp-servers
end
