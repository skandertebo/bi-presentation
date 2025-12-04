#!/bin/bash

# Demo: DELETE operations - This will trigger CDC events

echo "🔴 CDC DEMO: DELETE Operations"
echo "================================"
echo ""
echo "Deleting records from the database..."
echo ""

# Delete old transactions
echo "1️⃣ Deleting a completed transaction..."
docker exec -i mysql mysql -uroot -pdebezium sales_db <<EOF
DELETE FROM sales_transactions 
WHERE transaction_id = 1 
LIMIT 1;
EOF
echo "   ✅ Transaction deleted"
echo ""

# Delete inventory item
echo "2️⃣ Deleting an inventory item..."
docker exec -i mysql mysql -uroot -pdebezium sales_db <<EOF
DELETE FROM inventory 
WHERE product_name = 'USB-C Cable'
LIMIT 1;
EOF
echo "   ✅ Inventory item deleted: USB-C Cable"
echo ""

echo "✨ DELETE operations completed!"
echo ""
echo "⚠️  CDC captures deletions with tombstone events"
echo "💡 View the DELETE events in Kafka:"
echo "   ./scripts/view-cdc-events.sh sales_transactions"
echo ""

