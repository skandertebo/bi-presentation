#!/bin/bash

# Demo: INSERT operations - This will trigger CDC events

echo "🔵 CDC DEMO: INSERT Operations"
echo "================================"
echo ""
echo "Inserting new records into the database..."
echo ""

# Insert a new customer
echo "1️⃣ Inserting a new customer..."
docker exec -i mysql mysql -uroot -pdebezium sales_db <<EOF
INSERT INTO customers (first_name, last_name, email, city, country) 
VALUES ('Ahmed', 'Hassan', 'ahmed.hassan@email.com', 'Dubai', 'UAE');
EOF
echo "   ✅ Customer inserted: Ahmed Hassan"
echo ""

# Insert a new sale
echo "2️⃣ Inserting a new sale transaction..."
docker exec -i mysql mysql -uroot -pdebezium sales_db <<EOF
INSERT INTO sales_transactions (customer_id, product_name, quantity, unit_price, total_amount, status)
VALUES (1, 'USB-C Cable', 5, 12.99, 64.95, 'COMPLETED');
EOF
echo "   ✅ Sale transaction inserted: 5x USB-C Cable"
echo ""

# Update inventory
echo "3️⃣ Updating inventory stock..."
docker exec -i mysql mysql -uroot -pdebezium sales_db <<EOF
INSERT INTO inventory (product_name, category, stock_quantity, unit_price)
VALUES ('Gaming Mouse', 'Electronics', 100, 59.99);
EOF
echo "   ✅ Inventory updated: Gaming Mouse added"
echo ""

echo "✨ INSERT operations completed!"
echo ""
echo "💡 Check Kafka topics to see CDC events:"
echo "   ./scripts/view-cdc-events.sh sales_transactions"
echo "   ./scripts/view-cdc-events.sh customers"
echo "   ./scripts/view-cdc-events.sh inventory"
echo ""

