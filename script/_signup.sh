#!/bin/bash
curl -X POST http://localhost:4100/auth/signup -H "Content-Type: application/json" -d "{\"name\": \"Fox Admin\", \"email\": \"fox@forest.com\", \"password\": \"secure_password_123\"}"