#!/bin/bash
# Using -v to see the 'Cookie' header in the output
if [ -f "token/cookies.txt" ]; then
    # ทดสอบ status ก่อน ถ้ายังเขียวอยู่ไม่ต้อง login ซ้ำ
    CHECK=$(sh ./_status.sh | grep "AUTHENTICATED")
    if [ ! -z "$CHECK" ]; then
        echo -e "🦊 \033[1;32mYou are already in the den!\033[0m No need to login again."
        exit 0
    fi
    # ถ้าอยากจะ Login ใหม่จริงๆ ให้ล้างคุกกี้ก่อนส่ง
    rm token/cookies.txt
fi

RESPONSE_BODY=$(curl -v -X POST http://127.0.0.1:4100/auth/login \
     -H "Content-Type: application/json" \
     -c token/cookies.txt \
     -b token/cookies.txt \
     -d "{\"email\": \"fox@forest.com\", \"password\": \"secure_password_123\"}")

echo "$RESPONSE_BODY" | grep -oP '(?<="accessToken":")[^"]*' > token/access_token.txt
echo -e "$RESPONSE_BODY"