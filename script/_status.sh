#!/bin/bash
# ._status.sh

# 🟠 Receive arguments to check if the query is being run repeatedly.
IS_RETRY=$1

printf "🦊 Checking Session Health... %s\n\n" "$([ "$IS_RETRY" == "--retry" ] && echo "(Retry Mode)")"

# 1. Prepare access token.
ACCESS_TOKEN_FILE="token/access.token.key"
AUTH_HEADER=""

if [ -f "$ACCESS_TOKEN_FILE" ]; then
    TOKEN=$(cat "$ACCESS_TOKEN_FILE")
    AUTH_HEADER="Authorization: Bearer $TOKEN"
fi

# 2. Fetch the status
RESPONSE=$(curl -s -i -X GET http://127.0.0.1:4100/auth/status \
    -H "$AUTH_HEADER" \
    -b token/cookie.log)

HTTP_STATUS=$(echo "$RESPONSE" | grep HTTP | awk '{print $2}')
HEADERS=$(echo "$RESPONSE" | sed -e '/^\r$/q')
BODY=$(echo "$RESPONSE" | sed -e '1,/^\r$/d')


if [ "$HTTP_STATUS" == "429" ]; then
    printf "🛡️ \033[1;33m[RATE LIMITED]\033[0m\n"
    REMAINING=$(echo "$HEADERS" | grep -i "RateLimit-Reset" | awk '{print $2}' | tr -d '\r')
    printf "⏳ Try again in: %s seconds.\n" "${REMAINING:-?}"

elif [ "$HTTP_STATUS" == "200" ]; then
    CLEAN_BODY=$(echo "$RESPONSE" | tail -n 1)
    EMAIL=$(echo "$CLEAN_BODY" | perl -nle 'print $1 if /"email":"([^"]*)"/')
    
#---------
    # 1. Extract the time (extract only the ISO numbers and symbols).
    EXPIRES=$(echo "$CLEAN_BODY" | perl -nle 'print $1 if /"expiresAt":"([^"]*)"/')
    
    # 2. Convert to Epoch (UTC)
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # For macOS (BSD date):
        # Must specify TZ=UTC and the format must match the one sent by the server (ISO 8601).
        # Removed the millisecond .000Z part to make the macOS date easier to read.
        ISO_SIMPLE=$(echo "$EXPIRES" | cut -d'.' -f1)
        EXP_SECONDS=$(TZ=UTC date -j -f "%Y-%m-%dT%H:%M:%S" "$ISO_SIMPLE" +%s)
    else
        # For Windows/Linux (GNU date):
        # date -d is smart enough to know that "Z" is UTC.
        EXP_SECONDS=$(date -d "$EXPIRES" +%s)
    fi

    # 3. Retrieving the current time (UTC Epoch)
    # Forcing TZ=UTC for accuracy (even though %s is usually UTC anyway)
    NOW_SECONDS=$(TZ=UTC date +%s)
    
    # 4. DEBUGING
    
    DIFF=$((EXP_SECONDS - NOW_SECONDS))
#---------

    printf "✅ \033[1;32mAUTHENTICATED\033[0m\n"
    printf "📧 User: %s\n" "$EMAIL"
    printf "🕒 Expires: %s\n" "$EXPIRES"

    if [ $DIFF -gt 0 ]; then
        D=$((DIFF / 86400))
        H=$(( (DIFF % 86400) / 3600 ))
        M=$(( (DIFF % 3600) / 60 ))
        S=$((DIFF % 60))
        printf "⏳ Remaining: "
        [ $D -gt 0 ] && printf "%dd " $D
        [ $H -gt 0 ] && printf "%dh " $H
        [ $M -gt 0 ] && printf "%dm " $M
        printf "%ds\n" $S
    else
        printf "⏳ Remaining: \033[1;31mEXPIRED\033[0m\n"
    fi
    
    if [[ "$AUTH_HEADER" != "" ]]; then
        printf "🔑 Method: \033[1;36mJWT (Bearer Token)\033[0m\n"
    fi

elif [ "$HTTP_STATUS" == "401" ]; then
    # 🟠 If already tried Retrying once but are still getting a 401 error, stop immediately.
    if [ "$IS_RETRY" == "--retry" ]; then
        printf "❌ \033[1;31mSTILL UNAUTHORIZED AFTER REFRESH\033[0m\n"
        printf "💡 Action: Auto-refresh failed to restore access. Please 'sh ./_login.sh' manually.\n"
        exit 1
    fi

    printf "⚠️  \033[1;33mACCESS TOKEN EXPIRED\033[0m\n"
    printf "🔄 Attempting automatic refresh (1 attempt)...\n"
    
    # Run the refresh token script
    sh ./_refresh.sh > /dev/null 2>&1
    
    if [ $? -eq 0 ]; then
        printf "✨ Refresh command executed. Re-verifying status...\n"
        # 🟠 Pass the argument '--retry' to prevent an infinite loop.
        exec sh "$0" "--retry"
    else
        printf "❌ \033[1;31mAUTO-REFRESH SCRIPT FAILED\033[0m\n"
        printf "\033[1;31mPLEASE LOGIN\033[0m\n"
        exit 1

    fi
    
else 
    printf "❌ \033[1;31mSERVER ERROR (%s)\033[0m\n" $HTTP_STATUS
    echo "$BODY"
fi