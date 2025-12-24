#!/bin/bash
# ._token.sh

ACCESS_TOKEN_FILE="token/access_token.txt"

# 1. ตรวจสอบว่ามีไฟล์ cookies.txt ไหม
if [ ! -f "token/cookies.txt" ]; then
    echo "❌ Error: token/cookies.txt not found. Please run _login.sh first."
    exit 1
fi

# 2. Extract Token โดยใช้ awk (สกัดจาก Netscape cookie format)
TOKEN=$(awk '/better-auth.session_token/ {print $NF}' token/cookies.txt)


if [ -z "$TOKEN" ]; then
    echo "❌ Error: Could not extract token. cookies.txt might be empty or invalid."
else
    # โชว์ท้าย Token เพื่อความมั่นใจ
    echo "🦊 Current Token in Storage: $TOKEN" 

    if [ -f token/access_token.txt ]; then
        ACCESS_TOKEN=$(cat "$ACCESS_TOKEN_FILE")
        echo "🦊 Access Token: $ACCESS_TOKEN" 
    fi
    
    # บันทึกลงในที่ใหม่ (ตามโครงสร้าง Enterprise)
    echo "$TOKEN" > token/session_token.txt
    
    echo "✅ Token updated in token/session_token"
fi