#!/bin/bash

# Register Debezium MySQL Connector
# This script configures Debezium to capture changes from MySQL

echo "🔧 Waiting for Debezium Connect to be ready..."
until curl -f -s http://localhost:8083/ > /dev/null; do
    echo "Waiting for Debezium..."
    sleep 5
done

echo "✅ Debezium is ready!"
echo ""
echo "🚀 Registering MySQL CDC Connector..."
echo ""

curl -i -X POST -H "Accept:application/json" -H "Content-Type:application/json" \
  localhost:8083/connectors/ -d '{
  "name": "sales-mysql-connector",
  "config": {
    "connector.class": "io.debezium.connector.mysql.MySqlConnector",
    "tasks.max": "1",
    "database.hostname": "mysql",
    "database.port": "3306",
    "database.user": "root",
    "database.password": "debezium",
    "database.server.id": "184054",
    "topic.prefix": "sales_db",
    "database.include.list": "sales_db",
    "table.include.list": "sales_db.sales_transactions,sales_db.customers,sales_db.inventory",
    "schema.history.internal.kafka.bootstrap.servers": "kafka:29092",
    "schema.history.internal.kafka.topic": "schema-changes.sales_db",
    "include.schema.changes": "true",
    "snapshot.mode": "initial",
    "time.precision.mode": "connect",
    "decimal.handling.mode": "double"
  }
}'

echo ""
echo ""
echo "✅ Connector registered!"
echo ""
echo "📊 Check connector status:"
echo "   curl -s http://localhost:8083/connectors/sales-mysql-connector/status | jq"
echo ""
echo "🎯 Kafka topics created:"
echo "   - sales_db.sales_db.sales_transactions"
echo "   - sales_db.sales_db.customers"
echo "   - sales_db.sales_db.inventory"
echo ""

