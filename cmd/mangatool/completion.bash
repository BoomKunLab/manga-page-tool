_mangatool_completion() {
    local current="$2" candidate words path_kind entry index
    local -a subcommands descriptions=()
    COMPREPLY=()

    if (( COMP_CWORD == 1 )); then
        _mangatool_command_descriptions
        for entry in "${subcommands[@]}"; do
            candidate="${entry%%:*}"
            [[ $candidate == "$current"* ]] || continue
            COMPREPLY+=("$candidate")
            descriptions+=("${entry#*:}")
        done

        # Tab, !, ?, and @ complete a common prefix or list ambiguous matches.
        # Other modes can insert an individual match, so keep bare names there.
        case "${COMP_TYPE-}" in
            9|33|63|64)
                if (( ${#COMPREPLY[@]} > 1 )); then
                    for index in "${!COMPREPLY[@]}"; do
                        printf -v entry '%-12s -- %s' "${COMPREPLY[index]}" "${descriptions[index]}"
                        COMPREPLY[index]="$entry"
                    done
                fi
                ;;
        esac
        return 0
    else
        case "${COMP_WORDS[1]}:$COMP_CWORD" in
            convert:2)
                case "$current" in
                    */*) path_kind=directory ;;
                    *) words='jpg jpeg webp png' ;;
                esac
                ;;
            completion:2) words='bash zsh' ;;
            convert:3|crop:2|append-all:2|split-all:2|rename:2) path_kind=directory ;;
            append:*) path_kind=page ;;
            split:*) path_kind=spread ;;
        esac
    fi

    if [[ -n $words ]]; then
        while IFS= read -r candidate; do
            COMPREPLY+=("$candidate")
        done < <(compgen -W "$words" -- "$current")
    elif [[ $path_kind == directory ]]; then
        if type compopt >/dev/null 2>&1; then compopt -o filenames; fi
        while IFS= read -r candidate; do
            COMPREPLY+=("$candidate")
        done < <(compgen -d -- "$current")
    elif [[ -n $path_kind ]]; then
        if type compopt >/dev/null 2>&1; then compopt -o filenames; fi
        while IFS= read -r candidate; do
            if [[ -d $candidate ]]; then
                COMPREPLY+=("$candidate")
            elif [[ -f $candidate ]]; then
                case "$candidate" in
                    *.[pP][nN][gG]|*.[jJ][pP][gG]|*.[jJ][pP][eE][gG]) COMPREPLY+=("$candidate") ;;
                    *.[wW][eE][bB][pP])
                        if [[ $path_kind == spread ]]; then COMPREPLY+=("$candidate"); fi
                        ;;
                esac
            fi
        done < <(compgen -f -- "$current")
    fi

    return 0
}

if type compopt >/dev/null 2>&1; then
    complete -F _mangatool_completion mangatool
else
    complete -o filenames -F _mangatool_completion mangatool
fi
