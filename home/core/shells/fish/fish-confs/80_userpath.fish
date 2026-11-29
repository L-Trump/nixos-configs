# Both lists are empty on purpose: the user-level bin directories live in
# home.sessionPath (home/core/shells/base.nix), which lands earlier than this
# file and is shell-independent. Keep the plumbing for one-off, session-only
# tweaks (append has no sessionPath equivalent).
set path_prepend
set path_append

if test (count $path_prepend) -gt 0
    fish_add_path -Pp $path_prepend
end

if test (count $path_append) -gt 0
    fish_add_path -Pa $path_append
end
