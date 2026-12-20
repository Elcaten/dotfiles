status is-interactive; or return
set -q fish_private_mode; and return
string match -qr '^block:[0-9a-f-]+$' -- "$REX_BLOCK"; or return
test "$__rex_parent_fish" = "$REX_BLOCK"; and return
set -gx __rex_parent_fish "$REX_BLOCK"

set -l cache ~/.cache
set -q XDG_CACHE_HOME; and set cache $XDG_CACHE_HOME
set -l dir "$cache/rex-fish"
test -d "$dir"; or mkdir -p -m 700 "$dir"; or return
set -l record "$dir/$REX_BLOCK"

# Keep unfinished commands, respecting Fish's leading-space history opt-out.
function __rex_save --on-event fish_preexec --inherit-variable record
    string match -q ' *' -- "$argv[1]"; and return
    printf '%s\n%s' "$PWD" "$argv[1]" >"$record"
end

function __rex_clear --on-event fish_postexec --inherit-variable record
    test -f "$record"; and command rm -f "$record"
end

function __rex_restore --on-event fish_prompt --inherit-variable record
    functions -e __rex_restore
    test -f "$record"; or return
    begin
        read -f directory
        read -fz line
    end <"$record"
    __rex_clear
    if test "$directory" = "$PWD"; and not commandline | string length -q
        commandline -r -- "$line"
    end
end
