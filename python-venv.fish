#!/usr/bin/env fish

set python_version "3.11"

if test (count $argv) -gt 1
    echo "usage: python-venv.fish [NAME]" && exit 1
else if test (count $argv) -eq 1
    set venv_name $argv[1]
else
    set venv_name venv
end

python{$python_version} -m venv $venv_name

source {$venv_name}/bin/activate.fish || exit 1

python -m pip install -U pip setuptools

if test -e requirements.txt
    python -m pip install -r requirements.txt
end
