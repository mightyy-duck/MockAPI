#!/bin/bash
# ._refresh.sh

echo -e "🔄 Refreshing Access Token...\n"

# ส่งคำขอไปที่ endpoint refresh โดยใช้ Cookie (RefreshToken) ที่เรามี
RESPONSE=$(curl -s -i -X POST http://127.0.0.1:4100/auth/refresh \
    -b token/cookies.txt)

HTTP_STATUS=$(echo "$RESPONSE" | grep HTTP | awk '{print $2}')
RESPONSE_BODY=$(echo "$RESPONSE" | tail -n 1)

if [ "$HTTP_STATUS" == "200" ]; then
    # 🟠 ดึง Access Token ใบใหม่ที่ Server ส่งมาให้
    NEW_TOKEN=$(echo "$RESPONSE_BODY" | grep -oP '(?<="accessToken":")[^"]*')
    
    if [ ! -z "$NEW_TOKEN" ]; then
        echo "$NEW_TOKEN" > token/access_token.txt
        echo -e "✅ \033[1;32mSUCCESS\033[0m: New Access Token issued!"
        echo -e "🔑 New Token: ${NEW_TOKEN}"
        exit 0 # ส่ง Exit Code 0 เพื่อให้ status.sh รู้ว่าสำเร็จ
    else
        echo -e "⚠️ Received 200 but no token in body."
        exit 1 # ส่ง Exit Code 1 เพื่อบอกว่าล้มเหลว
    fi
else
    echo -e "❌ \033[1;31mREFRESH FAILED ($HTTP_STATUS)\033[0m"
    echo "$RESPONSE_BODY"
    exit 1 # ส่ง Exit Code 1 เพื่อบอกว่าล้มเหลว
fi