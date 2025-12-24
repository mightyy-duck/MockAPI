#!/bin/bash
# ._logout.sh

echo "🦊 Initiating Logout Process..."
# ลบไฟล์ทั้งหมดในโฟลเดอร์ token
if [[ -d "token" && ( -f "token/access_token.txt" || -f "token/cookies.txt" || -f "token/current_token.txt" ) ]]; then
    # 3. 🧹 Total Local Cleanup (The Systematic Way)
    echo -e "🗑️ Clearing all session artifacts..."
    rm -f token/*
    echo "✨ Cleaned: token/*"
fi
# 1. Trigger Server-side Logout
# ส่งคุกกี้ไปบอก Server ให้ลบ Session ใน DB ด้วย
RESPONSE=$(curl -s -X POST http://127.0.0.1:4100/auth/logout \
     -b token/cookies.txt)

# 2. Check if already logged out (Server-side check)
if [[ "$RESPONSE" == *"already logged out"* ]]; then
    echo -e "⚠️ $RESPONSE"
else
    echo -e "✅ Server: Logout successful."
    echo -e "\n$RESPONSE"
    echo -e "🦊 Logout Complete. Workspace is clean. 🟠"

fi