#!/bin/bash
# Simple script to run this app
# check if it is run as root

set -e

if [ "$EUID" -ne 0 ]; then
    echo "Script must be run as root!!!"
    exit
fi

echo "Ensuring Python and venv packages"
apt update -y
apt install -y python3 python3-pip python3-venv

if [ ! -d "./venv" ]; then
    echo "Creating virtual environment..."
    python3 -m venv venv
fi

source ./venv/bin/activate

if [ ! -f requirements.txt ]; then
    echo "requirements.txt not found!"
    exit 1
  else 
    echo "Found requirements.txt"
    echo "Installing dependencies..."
    pip install --upgrade pip
    pip install -r requirements.txt
fi

echo "Setup complete. To run the application, use:"
echo "python app.py"
