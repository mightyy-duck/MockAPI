#!/bin/bash
# ._refresh.sh

echo -e "🔄 Refreshing Access Token...\n"

# Send a request to the endpoint to refresh using the cookie (RefreshToken) we have.
RESPONSE=$(curl -s -i -X POST http://127.0.0.1:4100/auth/refresh \
    -b token/cookie.log)

HTTP_STATUS=$(echo "$RESPONSE" | grep HTTP | awk '{print $2}')
RESPONSE_BODY=$(echo "$RESPONSE" | tail -n 1)

if [ "$HTTP_STATUS" == "200" ]; then
    # 🟠 Retrieving the new Access Token sent from the server.
    NEW_TOKEN=$(echo "$RESPONSE_BODY" | perl -nle 'print $& if m{(?<="accessToken":")[^"]*}')
    
    if [ ! -z "$NEW_TOKEN" ]; then
        echo "$NEW_TOKEN" > token/access.token.key
        printf "✅ \033[1;32mSUCCESS\033[0m: New Access Token issued!"
        printf "🔑 New Token: %s" $NEW_TOKEN
        exit 0
    else
        printf "⚠️ Received 200 but no token in body."
        exit 1
    fi
else
    printf "❌ \033[1;31mREFRESH FAILED (%s)\033[0m" $HTTP_STATUS
    echo "$RESPONSE_BODY"
    exit 1
fi