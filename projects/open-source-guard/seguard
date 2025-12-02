#!/bin/bash

if [ -d "venv" ]; then
  source ./venv/bin/activate
else
  echo "Warning: 'venv' not found. Please run ./install.sh First!!"
  exit
fi

export PYTHONPATH=$PYTHONPATH:$(pwd)/src

python src/run.py
