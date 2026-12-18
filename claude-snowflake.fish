#!/usr/bin/env fish

if test (count $argv) -lt 2
    echo "usage: claude-snowflake.fish CONNECTION PROMPT ..." && exit 0
end

set connections (snow connection list --format json | jq -r '.[].connection_name')
set connection $argv[1]
set prompt (echo $argv[2..] | string collect)
set filename "claude-snowflake.sql"

rm -i $filename

if not contains $connection $connections
    echo $connection" is not a valid connection" && exit 1
end

/opt/local/bin/claude \
    --model claude-sonnet-5-5 \
    --permission-mode dontAsk \
    --tools Write \
    --allowed-tools Write \
    --print $prompt" - answer with a snowflake query and write it to "$filename \
    --continue

test -e $filename || exit 1

set_color blue && cat $filename && set_color normal

read -P \n"run [y/N]? " a

string match -q -i y $a || exit 0

snow sql --connection $connection --filename $filename
