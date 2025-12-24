#!/bin/bash
# [warning]  Make sure you have these package
# bun add better-auth drizzle-orm
# bun add -d better-sqlite3 drizzle-kit

# To get your project running now that you have the config, run these three commands in order:
# Generate Migrations
bunx drizzle-kit generate

# Push to Database
bunx drizzle-kit push

# Verify with Studio
bunx drizzle-kit studio