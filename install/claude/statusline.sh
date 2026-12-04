#!/usr/bin/env bash
# Claude Code status line.
#
# Minimal grayscale layout:
# model/effort - (dir name) - (git branch +staged ~unstaged ?untracked ^ahead vbehind) - (week %time token %token) - (ctx %)

set -u

COLOR_RESET=$'\033[0m'
COLOR_DIM=$'\033[38;2;96;96;96m'
COLOR_MUTED=$'\033[38;2;132;132;132m'
COLOR_TEXT=$'\033[38;2;176;176;176m'
COLOR_STRONG=$'\033[38;2;214;214;214m'
COLOR_WARN=$'\033[38;2;196;160;128m'
COLOR_ERROR=$'\033[38;2;220;150;150m'

append_segment() {
    local text=$1
    if [[ -z "$text" ]]; then
        return
    fi

    if [[ -n "${segments:-}" ]]; then
        segments+=" ${COLOR_DIM}-${COLOR_RESET} "
    fi
    segments+="$text"
}

# Print "(<label> <body>)" with dim parens and label, so the values stand out.
group() {
    local label=$1
    local body=$2
    printf '%s' "${COLOR_DIM}(${label}${COLOR_RESET} ${body}${COLOR_DIM})${COLOR_RESET}"
}

# Print "<percent>%" colored by how close the percent is to the limit.
# An optional pace percent also warns when usage runs ahead of it: amber when ahead,
# red when more than PACE_AHEAD_ERROR points ahead. The stronger warning wins.
# Prints nothing when the percent is missing, so absent values drop out of the line.
PACE_AHEAD_ERROR=15
percent_value() {
    local percent=$1
    local pace=${2:-}
    if [[ ! "$percent" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
        return
    fi

    local percent_int=${percent%.*}
    # Severity: 0 normal, 1 warn, 2 error.
    local severity=0
    if (( percent_int >= 90 )); then
        severity=2
    elif (( percent_int >= 75 )); then
        severity=1
    fi
    if [[ "$pace" =~ ^[0-9]+$ ]]; then
        local ahead=$(( percent_int - pace ))
        if (( ahead > PACE_AHEAD_ERROR )); then
            severity=2
        elif (( ahead > 0 && severity < 1 )); then
            severity=1
        fi
    fi

    local color="$COLOR_TEXT"
    if (( severity == 2 )); then
        color="$COLOR_ERROR"
    elif (( severity == 1 )); then
        color="$COLOR_WARN"
    fi
    printf '%s' "${color}${percent_int}%${COLOR_RESET}"
}

# Print how much of the 7 day window has elapsed, as a whole percent, so token use
# can be compared against pace. The window start is derived from its reset time.
week_elapsed_percent() {
    local resets_at=$1
    if [[ ! "$resets_at" =~ ^[0-9]+$ ]]; then
        return
    fi

    local week_seconds=604800
    local remaining_seconds=$(( resets_at - $(date +%s) ))
    # Clamp so a stale or early reset time still prints a value in 0..100.
    if (( remaining_seconds < 0 )); then
        remaining_seconds=0
    elif (( remaining_seconds > week_seconds )); then
        remaining_seconds=$week_seconds
    fi
    # Both operands are non-negative here, so integer division floors.
    printf '%d' $(( (week_seconds - remaining_seconds) * 100 / week_seconds ))
}

input=$(cat)

# The unit separator keeps empty fields in place; tab is whitespace, so read would merge them.
IFS=$'\x1f' read -r cwd model effort_level context_percent week_percent week_resets_at <<< "$(
    jq -r '
        [
            .workspace.current_dir // .workspace.project_dir // .cwd // "",
            (if (.model | type) == "object"
                then (.model.display_name // .model.name // .model.id // "")
                else (.model // "")
             end),
            (.effort.level // ""),
            (.context_window.used_percentage // ""),
            (.rate_limits.seven_day.used_percentage // ""),
            (.rate_limits.seven_day.resets_at // "")
        ] | map(tostring) | join("\u001f")
    ' <<< "$input" 2>/dev/null
)"

if [[ -z "$cwd" ]]; then
    cwd=$(pwd)
fi

cwd_name=$(basename "$cwd")
if [[ -z "$cwd_name" || "$cwd_name" == "/" ]]; then
    cwd_name="$cwd"
fi

if [[ -z "$model" || "$model" == "null" ]]; then
    model="Claude"
fi

segments=""

model_segment="${COLOR_TEXT}${model}${COLOR_RESET}"
if [[ -n "$effort_level" ]]; then
    model_segment+="${COLOR_DIM}/${COLOR_RESET}${COLOR_MUTED}${effort_level}${COLOR_RESET}"
fi
append_segment "$model_segment"

append_segment "$(group dir "${COLOR_MUTED}${cwd_name}${COLOR_RESET}")"

# Git group: "(git branch +staged ~unstaged ?untracked ^ahead vbehind)".
# Counts appear only when dirty; ahead/behind only when non-zero.
branch_name=""
if branch=$(git -C "$cwd" symbolic-ref --quiet --short HEAD 2>/dev/null); then
    branch_name="$branch"
elif branch=$(git -C "$cwd" rev-parse --short HEAD 2>/dev/null); then
    branch_name="@$branch"
fi

if [[ -n "$branch_name" ]]; then
    git_body="${COLOR_MUTED}${branch_name}${COLOR_RESET}"
    # -b adds a "## branch...upstream [ahead N, behind M]" header line, so one call
    # gives both the file counts and the upstream distance.
    status_output=$(git -C "$cwd" --no-optional-locks status --porcelain -b 2>/dev/null)
    status_header=$(printf '%s\n' "$status_output" | sed -n '1p')
    porcelain=$(printf '%s\n' "$status_output" | sed '1d')
    ahead_count=$(printf '%s' "$status_header" | sed -n 's/.*ahead \([0-9]*\).*/\1/p')
    behind_count=$(printf '%s' "$status_header" | sed -n 's/.*behind \([0-9]*\).*/\1/p')
    if [[ -n "$porcelain" ]]; then
        # One awk pass counts all three, so a render costs a single git status plus one awk.
        read -r staged_count unstaged_count untracked_count <<< "$(printf '%s\n' "$porcelain" | awk '
            substr($0,1,2) == "??" { untracked++; next }
            substr($0,1,1) != " " { staged++ }
            substr($0,2,1) != " " { unstaged++ }
            END { print staged + 0, unstaged + 0, untracked + 0 }
        ')"
        counts_color="$COLOR_TEXT"
        if (( unstaged_count > 0 || untracked_count > 0 )); then
            counts_color="$COLOR_WARN"
        fi
        git_body="${COLOR_STRONG}${branch_name}${COLOR_RESET} ${counts_color}+${staged_count} ~${unstaged_count} ?${untracked_count}${COLOR_RESET}"
    fi
    if [[ -n "$ahead_count" ]]; then
        git_body+=" ${COLOR_WARN}^${ahead_count}${COLOR_RESET}"
    fi
    if [[ -n "$behind_count" ]]; then
        git_body+=" ${COLOR_WARN}v${behind_count}${COLOR_RESET}"
    fi
    append_segment "$(group git "$git_body")"
fi

week_elapsed=$(week_elapsed_percent "$week_resets_at")
week_token=$(percent_value "$week_percent" "$week_elapsed")
if [[ -n "$week_token" ]]; then
    # The week label carries the share of the week elapsed, so token use reads against it.
    week_body="${COLOR_DIM}token${COLOR_RESET} ${week_token}"
    if [[ -n "$week_elapsed" ]]; then
        week_body="${COLOR_MUTED}${week_elapsed}%${COLOR_RESET} ${week_body}"
    fi
    append_segment "$(group week "$week_body")"
fi

context_value=$(percent_value "$context_percent")
if [[ -n "$context_value" ]]; then
    append_segment "$(group ctx "$context_value")"
fi

printf '%b' "$segments"
