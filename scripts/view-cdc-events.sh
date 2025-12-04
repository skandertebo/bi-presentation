#!/bin/bash

# View CDC events from Kafka topics
# Usage: ./view-cdc-events.sh [table_name]
# Example: ./view-cdc-events.sh sales_transactions

TABLE_NAME=${1:-sales_transactions}
TOPIC_NAME="sales_db.sales_db.$TABLE_NAME"

echo "📡 Viewing CDC Events for: $TABLE_NAME"
echo "=========================================="
echo "Topic: $TOPIC_NAME"
echo ""
echo "Consuming messages from Kafka..."
echo "Press CTRL+C to stop"
echo ""
echo "----------------------------------------"
echo ""

# Consume from Kafka topic with pretty formatting
docker exec kafka kafka-console-consumer \
  --bootstrap-server localhost:9092 \
  --topic "$TOPIC_NAME" \
  --from-beginning \
  --property print.key=true \
  --property print.value=true \
  --property key.separator=" => "

echo ""
echo "✅ Finished viewing CDC events"

