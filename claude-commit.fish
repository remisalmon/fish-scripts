#!/usr/bin/env fish

git add --patch || exit 1
git status --short
git diff --staged --quiet && exit 0

read -P "commit [y/N]? " a

string match -q -i $a y || exit 0

git diff --staged | /opt/local/bin/claude \
    --model claude-haiku-5-5 \
    --permission-mode dontAsk \
    --tools Bash \
    --allowed-tools "Bash(git commit *)" \
    --print "git commit this git diff with a one line lowercase message starting with a capitalized action verb - add claude-opus-5-5 as co author"
