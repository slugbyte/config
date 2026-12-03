# ~/dir 12ms jj *(desc)   or   ~/dir 1.2s git [*branch]
# | (orange when the last command failed)
function fish_prompt
    set -l last_status $status
    set -l gray5 (set_color 555555)
    set -l gray7 (set_color aaaaaa)
    set -l orange (set_color ffaa88)
    set -l reset (set_color normal)

    # vcs: try jj first (one call for dirty + desc), fall back to git
    set -l vcs ""
    set -l jj_out (jj log --no-graph -r @ -T 'concat(if(empty, "", "*"), "\t", description.first_line())' 2>/dev/null)
    if test $status -eq 0
        set -l parts (string split -m 1 \t -- $jj_out)
        set -l desc $parts[2]
        test -n "$desc"; or set desc "no desc"
        set vcs " $gray7$parts[1]($desc)"
    else
        set -l porcelain (git status --porcelain -b 2>/dev/null)
        if test $status -eq 0
            set -l branch (string replace -r '^## (.+?)(\.\.\..+)?$' '$1' -- $porcelain[1])
            test "$branch" = "HEAD (no branch)"; and set branch _
            set -l dirty ""
            test (count $porcelain) -gt 1; and set dirty "*"
            set vcs " $gray7"'git ['"$dirty$branch] "
        end
    end

    # how long the last command took
    set -l ms (math "$CMD_DURATION + 0")
    set -l took
    if test $ms -lt 1000
        set took $ms"ms"
    else if test $ms -lt 60000
        set took (math --scale=1 "$ms / 1000")"s"
    else
        set -l secs (math --scale=0 "$ms / 1000")
        set took (math --scale=0 "$secs / 60")"m"(math "$secs % 60")"s"
    end

    set -l prompt_color $gray5
    test $last_status -ne 0; and set prompt_color $orange

    printf "%s%s %s%s%s\n%s| %s" $gray5 (prompt_pwd -D 99) $took $vcs $reset $prompt_color $reset
end
