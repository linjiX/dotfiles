# shellcheck shell=bash
# `cur`, `words`, `cword` and `__git_cmd_idx` are set by Git's completion script before
# it calls `_git_review`.
# shellcheck disable=SC2154

# Completion for the custom `git review` command (bin/git-review).
# Shared by bash and zsh: both use Git's bash completion, which calls
# `_git_<subcommand>` for custom commands.

_git_review() {
    local arg_idx=$((cword - __git_cmd_idx))

    # `-c|--commit <commit> [<base>]` takes any commit; other forms take one argument.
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
