# lackluster colors for less and fish syntax highlighting

# less (man pages)
set -gx LESS_TERMCAP_md (set_color 7a7a7a) # bold
set -gx LESS_TERMCAP_mb (set_color 7788aa) # blink
set -gx LESS_TERMCAP_us (set_color 789978) # underline
set -gx LESS_TERMCAP_so (set_color --background 7788aa) # standout
set -gx LESS_TERMCAP_me (set_color normal)
set -gx LESS_TERMCAP_se (set_color normal)
set -gx LESS_TERMCAP_ue (set_color normal)

# fish syntax highlighting
set -l keyword 7a7a7a
set -l string 708090
set -l normal CCCCCC
set -l dim AAAAAA
set -l dark 2A2A2A
set -l comment 555555

set -g fish_color_normal $normal
set -g fish_color_command $normal
set -g fish_color_keyword $keyword
set -g fish_color_end $keyword
set -g fish_color_operator $keyword
set -g fish_color_redirection $keyword
set -g fish_color_quote $string
set -g fish_color_param $dim
set -g fish_color_option $dim
set -g fish_color_valid_path $dim
set -g fish_color_escape $normal
set -g fish_color_comment $comment
set -g fish_color_error --underline
set -g fish_color_autosuggestion $dark
set -g fish_color_selection --background=red
set -g fish_color_search_match --background=444444

set -g fish_pager_color_prefix $normal
set -g fish_pager_color_progress $dim
set -g fish_pager_color_completion $dim
set -g fish_pager_color_description $keyword
set -g fish_pager_color_selected_background --background=444444
