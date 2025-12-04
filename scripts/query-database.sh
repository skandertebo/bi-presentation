#!/bin/bash

# Quick database query helper

echo "📊 Quick Database Query Tool"
echo "============================="
echo ""
echo "Enter your SQL query (or press CTRL+C to exit):"
echo ""

docker exec mysql mysql -uroot -pdebezium sales_db

