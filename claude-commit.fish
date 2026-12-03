#!/usr/bin/env fish

git add --patch || exit 1
git status --short
git diff --staged --quiet && exit 0

read -P "commit [y/N]? " a

string match -q -i $a y || exit 0

set head (git rev-parse HEAD)

git diff --staged | /opt/local/bin/claude \
    --model claude-haiku-5-5 \
    --permission-mode dontAsk \
    --tools Bash \
    --allowed-tools "Bash(git commit *)" \
    --print "run git commit with a one line lowercase message starting with a capitalized action verb -- set claude-opus-5-5 as co-author"

test (git rev-parse HEAD) != $head || exit 1
