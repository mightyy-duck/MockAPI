#!/bin/bash
# _payload.sh

# 🟠 เปลี่ยนมาอ่านกุญแจดอกสั้น (JWT Access Token)
ACCESS_TOKEN="token/access_token.txt"

if [ ! -f "$ACCESS_TOKEN" ]; then
    echo -e "\n❌ Error: Access Token (JWT) not found."
    echo -e "💡 Try 'sh ./_refresh.sh' to get a valid JWT first! 🦊\n"
    exit 1
fi

TOKEN=$(cat "$ACCESS_TOKEN")

echo -e "\n🦊 Fetching data using JWT (Bearer Token)..."
echo -e "Token: ${TOKEN:0:15}..." 
echo -e "----------------------------------------"

curl -v -s -X GET http://127.0.0.1:4100/api/data \
     -H "Authorization: Bearer $TOKEN" \
     -H "Content-Type: application/json"

echo -e "\n----------------------------------------"
echo -e "✅ Request Complete."