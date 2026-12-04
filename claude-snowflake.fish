#!/usr/bin/env fish

if test (count $argv) -lt 2
    echo "usage: claude-snowflake.fish ENVIRONMENT PROMPT ..." && exit 0
end

set environments (cat ~/.snowflake/config.toml | string match -r "^\[connections\.\w+" | string split -f 2 ".")
set environment $argv[1]
set prompt (echo $argv[2..] | string collect)
set filename snowflake.sql

if not contains $environment $environments
    echo $environment" is not a valid environment" && exit 1
end

/opt/local/bin/claude \
    --model claude-sonnet-5-5 \
    --permission-mode dontAsk \
    --tools Write \
    --allowed-tools Write \
    --print $prompt" - answer with a snowflake query and write it to "$filename \
    --continue

test -e $filename || exit 1

set_color blue && cat $filename

read -P \n"run [y/N]? " a

string match -q -i $a y || exit 0

snow sql --environment $environment --filename $filename
