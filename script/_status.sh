#!/bin/bash
# ._status.sh

# 🟠 รับค่า Argument เพื่อเช็คว่าเป็นการรันซ้ำหรือไม่
IS_RETRY=$1

echo -e "🦊 Checking Session Health... $([ "$IS_RETRY" == "--retry" ] && echo "(Retry Mode)")\n"

# 1. เตรียมกุญแจ (AccessToken)
ACCESS_TOKEN_FILE="token/access_token.txt"
AUTH_HEADER=""

if [ -f "$ACCESS_TOKEN_FILE" ]; then
    TOKEN=$(cat "$ACCESS_TOKEN_FILE")
    AUTH_HEADER="Authorization: Bearer $TOKEN"
fi

# 2. Fetch the status
RESPONSE=$(curl -s -i -X GET http://127.0.0.1:4100/auth/status \
    -H "$AUTH_HEADER" \
    -b token/cookies.txt)

# --- (แกะ Headers และ Body เหมือนเดิม) ---
HTTP_STATUS=$(echo "$RESPONSE" | grep HTTP | awk '{print $2}')
HEADERS=$(echo "$RESPONSE" | sed -e '/^\r$/q')
BODY=$(echo "$RESPONSE" | sed -e '1,/^\r$/d')

# --- (Logic การตอบสนอง) ---

if [ "$HTTP_STATUS" == "429" ]; then
    echo -e "🛡️ \033[1;33m[RATE LIMITED]\033[0m"
    REMAINING=$(echo "$HEADERS" | grep -i "RateLimit-Reset" | awk '{print $2}' | tr -d '\r')
    echo -e "⏳ Try again in: ${REMAINING:-?} seconds."

elif [ "$HTTP_STATUS" == "200" ]; then
    # --- (Code 200 ของเดิมทั้งหมด - แสดงผลข้อมูลสำเร็จ) ---
    CLEAN_BODY=$(echo "$RESPONSE" | tail -n 1)
    EMAIL=$(echo "$CLEAN_BODY" | grep -oP '(?<="email":")[^"]*')
    EXPIRES=$(echo "$CLEAN_BODY" | grep -oP '(?<="expiresAt":")[^"]*')

    if [[ "$OSTYPE" == "darwin"* ]]; then
        EXP_SECONDS=$(date -j -f "%Y-%m-%dT%H:%M:%S" "${EXPIRES%.*}" +%s)
    else
        EXP_SECONDS=$(date -d "$EXPIRES" +%s)
    fi

    NOW_SECONDS=$(date +%s)
    DIFF=$((EXP_SECONDS - NOW_SECONDS))

    echo -e "✅ \033[1;32mAUTHENTICATED\033[0m"
    echo -e "📧 User: $EMAIL"
    echo -e "🕒 Expires: $EXPIRES"

    if [ $DIFF -gt 0 ]; then
        D=$((DIFF / 86400))
        H=$(( (DIFF % 86400) / 3600 ))
        M=$(( (DIFF % 3600) / 60 ))
        S=$((DIFF % 60))
        echo -en "⏳ Remaining: "
        [ $D -gt 0 ] && echo -n "${D}d "
        [ $H -gt 0 ] && echo -n "${H}h "
        [ $M -gt 0 ] && echo -n "${M}m "
        echo -e "${S}s"
    else
        echo -e "⏳ Remaining: \033[1;31mEXPIRED\033[0m"
    fi
    
    if [[ "$AUTH_HEADER" != "" ]]; then
        echo -e "🔑 Method: \033[1;36mJWT (Bearer Token)\033[0m"
    fi

elif [ "$HTTP_STATUS" == "401" ]; then
    # 🟠 ปรับปรุง: ถ้าเคยลอง Retry มาแล้วครั้งหนึ่งแต่ยัง 401 ให้หยุดทันที
    if [ "$IS_RETRY" == "--retry" ]; then
        echo -e "❌ \033[1;31mSTILL UNAUTHORIZED AFTER REFRESH\033[0m"
        echo -e "💡 Action: Auto-refresh failed to restore access. Please 'sh ./_login.sh' manually."
        exit 1
    fi

    echo -e "⚠️  \033[1;33mACCESS TOKEN EXPIRED\033[0m"
    echo -e "🔄 Attempting automatic refresh (1 attempt)..."
    
    # รันสคริปต์ refresh 
    sh ./_refresh.sh > /dev/null 2>&1
    
    if [ $? -eq 0 ]; then
        echo -e "✨ Refresh command executed. Re-verifying status..."
        # 🟠 ส่ง Argument '--retry' เข้าไปเพื่อป้องกัน Infinite Loop
        exec sh "$0" "--retry"
    else
        echo -e "❌ \033[1;31mAUTO-REFRESH SCRIPT FAILED\033[0m"
        echo -e "\033[1;31mPLEASE LOGIN\033[0m"
        exit 1

    fi
    
else 
    echo -e "❌ \033[1;31mSERVER ERROR ($HTTP_STATUS)\033[0m"
    echo "$BODY"
fi