function lsp-update --description "Update every LSP server and formatter nvim uses"
    # The servers dot_Brewfile installs for dot_config/nvim/lsp.
    brew upgrade lua-language-server ruff stylua terraform-ls
    go install golang.org/x/tools/gopls@latest
    go install github.com/terraform-linters/tflint@latest
    # rust-analyzer is a component of the toolchain.
    command -q rustup; and rustup update

    # The node-based ones are pinned: raise each pin to the latest version,
    # then install. package.json is a symlink into the chezmoi repo, so it is
    # written in place.
    set -l dir ~/.local/share/nvim/lsp-servers
    set -l manifest (path resolve $dir/package.json)
    for name in (jq -r '.dependencies | keys[]' $manifest)
        set -l latest (npm view $name version)
        or return
        set -l updated (jq --arg name $name --arg latest $latest '.dependencies[$name] = $latest' $manifest | string collect)
        or return
        printf '%s\n' $updated >$manifest
    end
    npm install --no-package-lock --no-fund --no-audit --prefix $dir
    or return

    if not git -C (path dirname $manifest) diff --quiet -- $manifest
        echo "lsp-update: pins changed, commit $manifest"
    end
end
