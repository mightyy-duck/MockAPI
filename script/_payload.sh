#!/bin/bash
# _payload.sh

ACCESS_TOKEN="token/access.token.key"

if [ ! -f "$ACCESS_TOKEN" ]; then
    printf "\n❌ Error: Access Token (JWT) not found.\n"
    printf "💡 Try 'sh ./_refresh.sh' to get a valid JWT first! 🦊\n"
    exit 1
fi

TOKEN=$(cat "$ACCESS_TOKEN")

printf "\n🦊 Fetching data using JWT (Bearer Token)...\n"
printf "Token: %s\n" $TOKEN
printf "----------------------------------------\n"

curl -v -s -X GET http://127.0.0.1:4100/api/data \
     -H "Authorization: Bearer $TOKEN" \
     -H "Content-Type: application/json"

printf "\n----------------------------------------\n"
printf "✅ Request Complete."