#!/bin/bash
# ._token.sh

ACCESS_TOKEN_FILE="token/access.token.key"

# 1. Check if a cookie.log file exists.
if [ ! -f "token/cookie.log" ]; then
    echo "❌ Error: token/cookie.log not found. Please run _login.sh first."
    exit 1
fi

# 2. Extract the token using awk (extracted from the Netscape cookie format).
TOKEN=$(awk '/better-auth.session_token/ {print $NF}' token/cookie.log)


if [ -z "$TOKEN" ]; then
    echo "❌ Error: Could not extract token. cookie.log might be empty or invalid."
else
    # Show the last digits of the token for verification.
    echo "🦊 Current Token in Storage: $TOKEN" 

    if [ -f token/access.token.key ]; then
        ACCESS_TOKEN=$(cat "$ACCESS_TOKEN_FILE")
        echo "🦊 Access Token: $ACCESS_TOKEN" 
    fi
    
    echo "$TOKEN" > token/session.token.key
    
    echo "✅ Token updated in token/session_token"
fi