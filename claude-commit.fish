#!/usr/bin/env fish

git add --patch || exit 1

cd (git rev-parse --show-toplevel)

git status --short
git diff --staged --quiet && exit 0

read -P "commit [y/N]? " a

string match -q -i $a y || exit 0

set head (git rev-parse HEAD)
set model (cat (status dirname)/claude-git.fish | string match -m 1 -r "claude[\w-]+")

test -z $model && exit 1

git diff --staged | /opt/local/bin/claude \
    --model claude-haiku-5-5 \
    --permission-mode dontAsk \
    --tools Bash \
    --allowed-tools "Bash(git commit *)" \
    --print "read this git diff --staged patch and run git commit --message=<one line lowercase message starting with a capitalized action verb> --message=<"$model" as co-author>" \
    --continue

test (git rev-parse HEAD) != $head || exit 1

git show --compact-summary
