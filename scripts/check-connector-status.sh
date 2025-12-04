#!/bin/bash

# Check the status of the Debezium connector

echo "📊 Debezium Connector Status"
echo "=============================="
echo ""

# Check if connector exists
if curl -s http://localhost:8083/connectors/sales-mysql-connector > /dev/null 2>&1; then
    echo "✅ Connector exists"
    echo ""
    
    # Get detailed status
    echo "Status Details:"
    curl -s http://localhost:8083/connectors/sales-mysql-connector/status | jq '.'
    
    echo ""
    echo "📋 List all connectors:"
    curl -s http://localhost:8083/connectors | jq '.'
else
    echo "❌ Connector not found. Please register it first using:"
    echo "   ./scripts/register-connector.sh"
fi

