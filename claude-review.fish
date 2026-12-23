#!/usr/bin/env fish

git rev-parse || exit 1

if test (count $argv) -ne 1
    echo "usage: claude-review.fish <remote ref>" && exit 0
end

set base (git rev-parse --abbrev-ref origin/HEAD | string replace "origin/" "")
set head $argv[1]

git fetch origin $base $head || exit 1

set diff (git diff --function-context --merge-base "origin/"$base "origin/"$head | string collect)

test -z $diff && exit 0

echo "claude-review.fish is reviewing "(set_color blue)$head(set_color normal)"..."\n

echo $diff | /opt/local/bin/claude \
    --model claude-sonnet-5-5 \
    --permission-mode dontAsk \
    --no-session-persistence \
    --tools Bash \
    --allowed-tools "Bash(git diff *),Bash(git grep *),Bash(git log *),Bash(git show *)" \
    --print "review this git diff for logic bugs, answer in github markdown format"
