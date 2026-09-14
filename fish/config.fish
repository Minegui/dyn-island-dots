if status is-interactive
    # Commands to run in interactive sessions can go here
    command -v fastfetch &>/dev/null && fastfetch
    set fish_greeting
end

starship init fish | source
