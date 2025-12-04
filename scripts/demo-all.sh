#!/bin/bash

# Run all CDC demo operations in sequence

echo "🎬 Running Complete CDC Demo"
echo "=============================="
echo ""
echo "This will demonstrate INSERT, UPDATE, and DELETE operations"
echo "with CDC capturing all changes in real-time!"
echo ""
echo "Press CTRL+C to stop, or wait 3 seconds to continue..."
sleep 3

echo ""
./scripts/demo-insert.sh

echo ""
echo "⏸️  Waiting 3 seconds before UPDATE demo..."
sleep 3
echo ""

./scripts/demo-update.sh

echo ""
echo "⏸️  Waiting 3 seconds before DELETE demo..."
sleep 3
echo ""

./scripts/demo-delete.sh

echo ""
echo "🎉 Complete CDC Demo Finished!"
echo ""
echo "📊 View all captured events:"
echo "   ./scripts/view-cdc-events.sh sales_transactions"
echo "   ./scripts/view-cdc-events.sh customers"
echo "   ./scripts/view-cdc-events.sh inventory"
echo ""
echo "🌐 Or open Kafdrop UI: http://localhost:9000"
echo ""

