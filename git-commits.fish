#!/usr/bin/env fish

set file (pwd)/git-commits.txt
set author (git config get user.email)
set pretty "%cs %s %b"
set commits

read -P "since [last Sunday]? " since
read -P "until [now]? " until
read -P "main/master branch only [Y/n]? " main

test -z $since && set since "last Sunday"
test -z $until && set until now
test -z $main && set main y

for git_repo in ~/Work/GitHub/HotelEngine/*/
    cd $git_repo

    if not git rev-parse
        continue
    end

    if test (string lower $main) = y
        set git_branch (git rev-parse --abbrev-ref origin/HEAD | string replace origin/ "")

        git fetch origin $git_branch

        set git_log (git log FETCH_HEAD --pretty={$pretty} --author={$author} --since={$since} --until={$until})
    else
        set git_log (git log --branches --pretty={$pretty} --author={$author} --since={$since}  --until={$until})
    end

    for i in $git_log
        if test -n $i
            set -a commits (path basename $git_repo)": "$i
        end
    end
end

if test -z (string join "" $commits)
    echo -e "---\nno git commits..."
else
    echo -e "---\ngit commits:"

    string join \n $commits | tee $file
end
