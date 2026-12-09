#!/usr/bin/env fish

git rev-parse || exit 1

if test (count $argv) -eq 0
    echo "usage: git-open.fish PATTERN ..." && exit 1
end

set editor (git config get core.editor)
set toplevel (git rev-parse --show-toplevel)
set pattern (string join ".*" $argv)
set files (git ls-files $toplevel | grep -i -r $pattern -) # matches git grep use of basic regexp (vs fish string match use of perl regexp)

if test (count $files) -eq 0
    set files (git grep -i -l $pattern $toplevel)
end

set files (string match -i -v -r "archives?/|artifacts?/" $files)

if test (count $files) -eq 0
    exit 1
end

echo (set_color green)"candidate(s):"(set_color normal)

set m (math $COLUMNS" - 8 - 1") # substract cat -n columns plus one empty column

string join \n $files | string shorten -l -m $m | cat -n -

if test (count $files) -eq 1
    set n 1
else
    read -P \n(set_color green)"choice: "(set_color normal) n
end

$editor $files[$n]
