#!/bin/bash

# Simple user authentication script for OpenVPN
# This script checks username/password combinations

# User database (username:password)
declare -A users=(
    ["client1"]="client1password"
    ["client2"]="client2password"
    ["admin"]="adminpassword"
)

# Get username and password from environment
USERNAME="$1"
PASSWORD="$2"

# Check if user exists and password is correct
if [[ -n "${users[$USERNAME]}" && "${users[$USERNAME]}" == "$PASSWORD" ]]; then
    echo "User $USERNAME authenticated successfully"
    exit 0
else
    echo "Authentication failed for user $USERNAME"
    exit 1
fi
