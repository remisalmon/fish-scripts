#!/usr/bin/env fish

if test (count $argv) -eq 0
    echo "usage: script-shell.fish BASH | SH | FISH | PY [NAME]" && exit 0
end

set filetype "."$argv[1]

if set -q argv[2]
    set filename $argv[2]$filetype
else
    set filename "script"$filetype
end

if test -e $filename
    echo $filename" already exits" && exit 1
end

switch $filetype
    case ".bash" ".sh"
        set filecont "#!/usr/bin/env bash"
    case ".fish"
        set filecont "#!/usr/bin/env fish"
    case ".py"
        set filecont "#!/usr/bin/env python"
        set filecont $filecont"\n\n\ndef main():\n    return\n\n\nif __name__ == \"__main__\":\n    main()"
    case "*"
        echo $filetype" is not implemented" && exit 1
end

echo -e $filecont >$filename

chmod +x $filename
