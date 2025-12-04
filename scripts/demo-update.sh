#!/bin/bash

# Demo: UPDATE operations - This will trigger CDC events

echo "🟡 CDC DEMO: UPDATE Operations"
echo "================================"
echo ""
echo "Updating existing records in the database..."
echo ""

# Update customer information
echo "1️⃣ Updating customer email..."
docker exec -i mysql mysql -uroot -pdebezium sales_db <<EOF
UPDATE customers 
SET email = 'john.doe.updated@email.com', city = 'Los Angeles'
WHERE customer_id = 1;
EOF
echo "   ✅ Customer updated: John Doe's email and city changed"
echo ""

# Update transaction status
echo "2️⃣ Updating transaction status from PENDING to COMPLETED..."
docker exec -i mysql mysql -uroot -pdebezium sales_db <<EOF
UPDATE sales_transactions 
SET status = 'COMPLETED'
WHERE status = 'PENDING';
EOF
echo "   ✅ Transaction status updated"
echo ""

# Update inventory quantities
echo "3️⃣ Updating inventory stock (simulating sales)..."
docker exec -i mysql mysql -uroot -pdebezium sales_db <<EOF
UPDATE inventory 
SET stock_quantity = stock_quantity - 10
WHERE product_name = 'Wireless Mouse';
EOF
echo "   ✅ Inventory decreased: Wireless Mouse stock reduced by 10"
echo ""

echo "✨ UPDATE operations completed!"
echo ""
echo "💡 The BEFORE and AFTER values are captured in CDC events!"
echo "   ./scripts/view-cdc-events.sh sales_transactions"
echo "   ./scripts/view-cdc-events.sh customers"
echo ""

