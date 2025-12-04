#!/bin/bash

# List all Kafka topics

echo "📋 Kafka Topics"
echo "==============="
echo ""

docker exec kafka kafka-topics \
  --bootstrap-server localhost:9092 \
  --list

echo ""
echo "💡 To view events from a topic:"
echo "   ./scripts/view-cdc-events.sh <table_name>"
echo ""
echo "🌐 Or use Kafdrop UI: http://localhost:9000"

