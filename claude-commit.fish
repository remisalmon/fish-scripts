#!/usr/bin/env fish

git rev-parse || exit 1

cd (git rev-parse --show-toplevel)

set system_prompt "
you are in a git repository

when using the bash tool:
- use git rm, git mv, git grep instead of rm, mv, grep
- run a single shell command per call

when writing or editing code:
- comment to add information, not restate the code
- handle edge cases when necessary, not by default
- check and remove unreachable code, even old code
- ignore unit tests, unless explicitly prompted to
- prefer a language standard library over packages
- bash scripts prefer --long flags, [ ] over [[ ]]
- sql and dbt views must list all selected columns
- python type hints and annotations are not needed
- never edit .fish files that are untracked by git
"

if git diff HEAD --quiet
    set commit n
else
    git status --short

    read -P \n(set_color blue)"commit? [y/N]: "(set_color normal) commit

    test -z $commit && set commit n
end

if test (string lower $commit) = y
    git diff --quiet || git add --patch
    git diff --staged --quiet && exit 0

    set tools Bash
    set allowed_tools "Bash(git commit *)"
    set print "run git commit with a one line lowercase message starting with a capitalized action verb, add yourself as co-author"
    set flags --continue
    set head (git rev-parse HEAD)
else
    git add --update

    set tools "Glob,Write,Edit,Read,Bash"
    set allowed_tools (string join "," \
        "Glob" \
        "Write" \
        "Edit(./**)" \
        "Read(./**),Read(~/.claude/**)" \
        "Bash(git diff *),Bash(git grep *),Bash(git log *),Bash(git ls-files *),Bash(git mv *),Bash(git rm *),Bash(git status *),Bash(git show *)" \
        "Bash(ls *)" \
        "Bash(mkdir *),Bash(rmdir *)" \
        "Bash(bash -n *),Bash(fish -n *)" \
        "Bash(pyflakes *)" \
        "Bash(terraform validate *)" \
    )
    set print
    set flags

    read -P (set_color blue)"continue? [Y/n]: "(set_color normal) continue
    read -P (set_color blue)"prompt: "(set_color normal) print

    test -z $print && exit 1
    test -z $continue && set continue y

    if test (string lower $continue) = y
        set flags --continue
    end
end

/opt/local/bin/claude \
    --model claude-opus-5-5 \
    --permission-mode dontAsk \
    --append-system-prompt $system_prompt \
    --tools $tools \
    --allowed-tools $allowed_tools \
    --print $print \
    $flags >claude-commit.md

glow claude-commit.md

if test (string lower $commit) = y
    test (git rev-parse HEAD) != $head || exit 1

    git show --compact-summary
end
