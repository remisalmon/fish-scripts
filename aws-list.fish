#!/usr/bin/env fish

set aws_account (aws sts get-caller-identity | jq -r '.Account')

test -z $aws_account && exit 1

set anchor "[profile "
set aws_config (cat ~/.aws/config)
set aws_profiles (string match -e $anchor $aws_config)

for i in (seq (count $aws_config))
    if string match -q -e $aws_account $aws_config[$i]
        break
    end
end

set aws_profile $aws_config[(math $i" - 2")]

for i in $aws_profiles
    set profile (string sub -s (string length $anchor) -e "-1" $i)

    if test $i = $aws_profile
        echo (set_color green)"*"$profile(set_color normal)
    else
        echo " "$profile
    end
end
