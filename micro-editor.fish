#!/usr/bin/env fish

if not path is -- $argv[-2]
    set -x MICRO_FILE $argv[-1]
else
    set -x MICRO_FILE
end

test (uname -s) = Linux && /usr/bin/micro $argv
test (uname -s) = Darwin && /opt/local/bin/micro $argv
