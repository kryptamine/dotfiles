function lsp-update --description "Update every LSP server and formatter nvim uses"
    # The servers dot_Brewfile installs for dot_config/nvim/lsp.
    brew upgrade lua-language-server ruff stylua terraform-ls
    go install golang.org/x/tools/gopls@latest
    go install github.com/terraform-linters/tflint@latest
    # rust-analyzer is a component of the toolchain.
    command -q rustup; and rustup update

    # The node-based ones are pinned: installing @latest raises the pins in
    # package.json, a symlink into the chezmoi repo.
    set -l manifest ~/.local/share/nvim/lsp-servers/package.json
    npm install --prefix (path dirname $manifest) (jq -r '.dependencies | keys[] + "@latest"' $manifest)
    or return

    set -l source (path resolve $manifest)
    if not git -C (path dirname $source) diff --quiet -- $source
        echo "lsp-update: pins changed, commit $source"
    end
end
