# shellcheck shell=bash
# `cur`, `words`, `cword` and `__git_cmd_idx` come from Git's completion.
# shellcheck disable=SC2154

# `git review` completion for bash and zsh, called by Git's completion.

_git_review() {
    local arg_idx=$((cword - __git_cmd_idx))

    # `-c <commit> [<base>]` takes up to two refs; other forms take one argument.
    if ((arg_idx > 1)); then
        case "${words[__git_cmd_idx + 1]}" in
        -c | --commit) ((arg_idx <= 3)) && __git_complete_refs ;;
        esac
        return
    fi

    case "$cur" in
    -*)
        # Options come from `git review --git-completion-helper`.
        __gitcomp_builtin review
        ;;
    *)
        __gitcomp_nl "$(__git for-each-ref --format='%(refname:strip=3)' refs/remotes/origin |
            grep -vx HEAD)"
        ;;
    esac
}
