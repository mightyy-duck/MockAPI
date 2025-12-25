#!/bin/bash
# ._logout.sh

echo "🦊 Initiating Logout Process..."
# Cleanup token/*
if [[ -d "token" && ( -f "token/access.token.key" || -f "token/cookie.log" || -f "token/current.token.key" ) ]]; then
    # 3. 🧹 Total Local Cleanup (The Systematic Way)
    printf "🗑️ Clearing all session artifacts.../n"
    rm -f token/*
    echo "✨ Cleaned: token/*"
fi
# 1. Trigger Server-side Logout
# Send a cookie to the server to tell it to delete the session in the database.
RESPONSE=$(curl -s -X POST http://127.0.0.1:4100/auth/logout \
     -b token/cookie.log)

# Extract only the last line (which is usually the JSON body)
JSON_BODY=$(printf "%s" "$RESPONSE" | tail -n 1)

# 2. Check if already logged out (Server-side check)
if [[ "$RESPONSE" == *"already logged out"* ]]; then
    
    printf "⚠️ Server Response Body: %s\n" "$JSON_BODY"
else
    printf "✅ Server: Logout successful.\n"
    printf "%s\n" "$JSON_BODY"
    printf "🦊 Logout Complete. Workspace is clean. 🟠\n"

fi