#!/bin/bash
# ._test_limit.sh

echo -e "🦊 Starting Brute Force Stress Test (Max 10 attempts)..."
echo -e "------------------------------------------------------"

for i in {1..10}
do
   echo -n "Attempt #$i: "
   
   # We use -w "%{http_code}" to see the status code specifically
   # -o /dev/null hides the long JSON body so the terminal stays clean
   STATUS=$(curl -s -o /dev/null -w "%{http_code}" -X POST http://127.0.0.1:4100/auth/login \
        -H "Content-Type: application/json" \
        -d '{"email":"fox@forest.com", "password":"secure_password_123"}')

   if [ "$STATUS" == "429" ]; then
       echo -e "\033[1;31m[BLOCKED]\033[0m - Status: $STATUS (Rate Limit Active 🛡️)"
       # If you want to stop once blocked, uncomment the next line:
       # break
   elif [ "$STATUS" == "401" ] || [ "$STATUS" == "400" ]; then
       echo -e "\033[1;33m[REJECTED]\033[0m - Status: $STATUS (Wrong Password)"
   else
       echo -e "[UNKNOWN] - Status: $STATUS"
   fi
   
   # Small sleep to make the output "Systematic" and readable
   sleep 0.2
done

echo -e "------------------------------------------------------"
echo -e "✅ Test Complete. Check your server logs for details. 🟠"