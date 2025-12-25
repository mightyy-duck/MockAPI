#!/bin/bash
# Using -v to see the 'Cookie' header in the output
if [ -f "token/cookie.log" ]; then
    # Test the status first. If it's still green, Don't need to log in again.
    CHECK=$(sh ./_status.sh | grep "AUTHENTICATED")
    if [ ! -z "$CHECK" ]; then
        printf "🦊 \033[1;32mYou are already in the den!\033[0m No need to login again."
        exit 0
    fi
    # Clear cookies.log
    rm token/cookie.log
fi

RESPONSE_BODY=$(curl -v -X POST http://127.0.0.1:4100/auth/login \
     -H "Content-Type: application/json" \
     -c token/cookie.log \
     -b token/cookie.log \
     -d "{\"email\": \"fox@forest.com\", \"password\": \"secure_password_123\"}")

# Extract only the last line (which is usually the JSON body)
JSON_BODY=$(printf "%s" "$RESPONSE_BODY" | tail -n 1)
if [ $JSON_BODY != *"INVALID_EMAIL_OR_PASSWORD"*  ]; then
    echo "$RESPONSE_BODY" | perl -nle 'print $& if m{(?<="accessToken":")[^"]*}' > token/access.token.key
fi

printf "%s\n" "$JSON_BODY"