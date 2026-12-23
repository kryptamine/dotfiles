function y --wraps yazi --description 'yazi, cd to its last directory on q (Q stays put)'
    set -l tmp (mktemp -t yazi-cwd.XXXXXX)
    command yazi $argv --cwd-file=$tmp
    if read -lz cwd <$tmp; and test "$cwd" != "$PWD"; and test -d "$cwd"
        builtin cd -- $cwd
    end
    command rm -f -- $tmp
end
