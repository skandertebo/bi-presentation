# CDC Demo: MySQL + Debezium + Kafka

## 🎯 Overview

This is a complete **Change Data Capture (CDC)** demonstration using:
- **MySQL** - Source database
- **Debezium** - CDC engine
- **Kafka** - Message streaming layer
- **Zookeeper** - Kafka coordination
- **Kafdrop** - Kafka web UI (optional)

Perfect for **Business Intelligence presentations** showing real-time data capture!

---

## 🏗️ Architecture

```
┌─────────────┐       ┌──────────────┐       ┌─────────┐       ┌─────────────────┐
│   MySQL     │──────▶│  Debezium    │──────▶│  Kafka  │──────▶│  BI Dashboard   │
│  Database   │       │    (CDC)     │       │ Topics  │       │  Data Warehouse │
└─────────────┘       └──────────────┘       └─────────┘       └─────────────────┘
                            ▲                      │
                            │                      ▼
                       Binlog Read          Event Streaming
```

---

## 📋 Prerequisites

- **Docker** & **Docker Compose** installed
- **8GB RAM** minimum
- **Ports available**: 3306 (MySQL), 9092 (Kafka), 8083 (Debezium), 9000 (Kafdrop)

---

## 🚀 Quick Start

### 1. Start All Services

```bash
docker-compose up -d
```

This will start:
- MySQL on port 3306
- Kafka on port 9092
- Debezium Connect on port 8083
- Kafdrop UI on port 9000

**Wait ~30 seconds** for all services to be ready.

### 2. Verify Services are Running

```bash
docker-compose ps
```

All services should show "Up" status.

### 3. Register Debezium Connector

```bash
./scripts/register-connector.sh
```

This configures Debezium to monitor MySQL changes and stream them to Kafka.

### 4. Check Connector Status

```bash
./scripts/check-connector-status.sh
```

You should see `"state": "RUNNING"`.

---

## 🎬 Running the Demo

### Option 1: Run Complete Demo (Recommended)

```bash
./scripts/demo-all.sh
```

This runs INSERT, UPDATE, and DELETE operations automatically.

### Option 2: Run Individual Operations

**Insert Demo:**
```bash
./scripts/demo-insert.sh
```

**Update Demo:**
```bash
./scripts/demo-update.sh
```

**Delete Demo:**
```bash
./scripts/demo-delete.sh
```

---

## 📊 Viewing CDC Events

### Method 1: Command Line (Simple)

View CDC events for a specific table:

```bash
./scripts/view-cdc-events.sh sales_transactions
```

```bash
./scripts/view-cdc-events.sh customers
```

```bash
./scripts/view-cdc-events.sh inventory
```

Press `CTRL+C` to stop.

### Method 2: Pretty Viewer (Recommended)

```bash
./scripts/view-cdc-events-pretty.py sales_transactions
```

This shows:
- ✅ Color-coded operations (INSERT/UPDATE/DELETE)
- 📝 BEFORE and AFTER values
- 🕒 Timestamps
- 📋 Structured JSON output

### Method 3: Kafdrop Web UI (Best for Presentations)

Open in browser:
```
http://localhost:9000
```

Navigate to topics like:
- `sales_db.sales_db.sales_transactions`
- `sales_db.sales_db.customers`
- `sales_db.sales_db.inventory`

---

## 🎯 What Each Operation Demonstrates

### INSERT (Create)
- **Business Value**: Captures new sales, customers, inventory in real-time
- **CDC Event**: Contains only `after` field with new record data
- **Use Case**: Real-time dashboard updates

### UPDATE
- **Business Value**: Tracks changes to existing data
- **CDC Event**: Contains both `before` and `after` fields
- **Use Case**: Audit trails, customer 360 view, fraud detection

### DELETE
- **Business Value**: Maintains complete data history
- **CDC Event**: Contains `before` field and tombstone marker
- **Use Case**: Compliance, GDPR tracking, data lineage

---

## 🎓 For Your Presentation

### Key Points to Highlight

1. **Real-Time Data Capture**
   - Changes appear in Kafka within milliseconds
   - No ETL lag or batch delays

2. **No Application Changes Required**
   - Debezium reads MySQL binlog directly
   - Zero code changes to your app

3. **Complete Change History**
   - BEFORE and AFTER values captured
   - Perfect for auditing and compliance

4. **Scalable Architecture**
   - Kafka handles millions of events/sec
   - Can feed multiple targets (warehouse, BI, ML models)

### Demo Flow Suggestion

1. **Show Architecture** (use diagram above)
2. **Start Services** (`docker-compose up -d`)
3. **Open Kafdrop** (http://localhost:9000)
4. **Run Insert Demo** and show events appearing
5. **Run Update Demo** and highlight BEFORE/AFTER
6. **Run Delete Demo** and explain tombstones
7. **Discuss Business Value** (see use cases below)

---

## 💼 Business Use Cases

### 1. Real-Time Sales Dashboard
```
New Sale → MySQL → CDC → Kafka → Power BI/Tableau
Result: Dashboard updates instantly (not next day)
```

### 2. Fraud Detection
```
Transaction → CDC → Kafka → ML Model → Alert
Result: Detect fraud in milliseconds
```

### 3. Customer 360
```
CRM + Website + Support → CDC → Data Lake → Unified View
Result: Complete customer interaction history
```

### 4. Inventory Sync
```
ERP Update → CDC → Kafka → E-commerce Site
Result: Real-time stock availability
```

### 5. Audit & Compliance
```
Any Change → CDC → Immutable Log in Kafka
Result: Who changed what, when, and previous value
```

---

## 🔧 Useful Commands

### Database Operations

**Query the database:**
```bash
./scripts/query-database.sh
```

**Or directly:**
```bash
docker exec -it mysql mysql -uroot -pdebezium sales_db
```

### Kafka Operations

**List all Kafka topics:**
```bash
./scripts/list-topics.sh
```

**Check specific topic:**
```bash
docker exec -it kafka kafka-topics \
  --bootstrap-server localhost:9092 \
  --describe --topic sales_db.sales_db.sales_transactions
```

### Debezium Operations

**Check connector:**
```bash
curl -s http://localhost:8083/connectors/sales-mysql-connector/status | jq
```

**Delete connector:**
```bash
curl -X DELETE http://localhost:8083/connectors/sales-mysql-connector
```

**Re-register connector:**
```bash
./scripts/register-connector.sh
```

---

## 📁 Project Structure

```
.
├── docker-compose.yml              # All services configuration
├── init-db/                        # MySQL initialization
│   ├── 01-create-tables.sql       # Table schemas
│   └── 02-insert-sample-data.sql  # Sample data
├── scripts/                        # Demo and utility scripts
│   ├── register-connector.sh      # Setup Debezium
│   ├── check-connector-status.sh  # Verify CDC is working
│   ├── demo-insert.sh             # INSERT demo
│   ├── demo-update.sh             # UPDATE demo
│   ├── demo-delete.sh             # DELETE demo
│   ├── demo-all.sh                # Run all demos
│   ├── view-cdc-events.sh         # View Kafka events
│   ├── view-cdc-events-pretty.py  # Pretty event viewer
│   ├── list-topics.sh             # List Kafka topics
│   └── query-database.sh          # Query MySQL
└── README.md                       # This file
```

---

## 🐛 Troubleshooting

### Quick Fixes

**Services won't start:**
```bash
docker-compose down
docker-compose up -d
sleep 30
```

**Connector registration hangs:**
```bash
# Check all services are running
docker-compose ps

# Should show 5 services "Up"
# If Kafka or Debezium are down, restart
docker-compose restart kafka debezium
```

**Connector already exists (409 error):**
This is OK! Check status:
```bash
curl -s http://localhost:8083/connectors/sales-mysql-connector/status | jq
```

**For complete troubleshooting guide, see:** [TROUBLESHOOTING.md](TROUBLESHOOTING.md)

---

## 🧹 Cleanup

### Stop all services (keep data)
```bash
docker-compose down
```

### Stop and remove all data
```bash
docker-compose down -v
```

---

## 📊 Sample Database Schema

### Tables Created

1. **sales_transactions** - Sales data with customer, product, amount
2. **customers** - Customer information with contact details
3. **inventory** - Product catalog with stock levels

### Sample Queries

```sql
-- View all customers
SELECT * FROM customers;

-- View recent transactions
SELECT * FROM sales_transactions ORDER BY transaction_date DESC LIMIT 10;

-- Check inventory
SELECT product_name, stock_quantity FROM inventory;
```

---

## 🎓 Next Steps

After mastering this demo, you can:

1. **Connect to a Real Data Warehouse**
   - Add Snowflake/BigQuery sink connector
   - Stream CDC events directly to warehouse

2. **Add BI Tool Integration**
   - Connect Power BI to Kafka via connector
   - Create real-time dashboards

3. **Implement Data Transformations**
   - Use Kafka Streams for real-time processing
   - Add data enrichment and aggregations

4. **Scale the Architecture**
   - Add multiple Kafka brokers
   - Distribute Debezium across connectors
   - Implement monitoring with Prometheus

---

## 📚 Resources

- [Debezium Documentation](https://debezium.io/documentation/)
- [Apache Kafka Documentation](https://kafka.apache.org/documentation/)
- [CDC Best Practices](https://debezium.io/blog/2019/02/19/reliable-microservices-data-exchange-with-the-outbox-pattern/)

---

## 🎉 Demo Tips for Presentation

### Before Presentation
1. Test everything at least once
2. Have Kafdrop open in browser
3. Prepare backup screenshots
4. Know your stopping points for Q&A

### During Presentation
1. Start with business problem (slow ETL, stale data)
2. Show architecture diagram
3. Run demo live (or show pre-recorded)
4. Highlight BEFORE/AFTER values
5. Connect to real BI use cases
6. End with business value metrics

### Visual Appeal
- Use Kafdrop UI for visual impact
- Show color-coded pretty viewer
- Compare "old way" vs CDC
- Display real-time update speed

---

## 📝 License

This demo is provided for educational purposes. Modify and use freely for your BI presentation!

---

## 🙋 Questions?

This demo covers the essential CDC concepts for a Business Intelligence presentation:
- ✅ Real-time data capture
- ✅ Complete change history
- ✅ No application changes needed
- ✅ Scalable architecture
- ✅ Multiple target systems

Good luck with your presentation! 🚀

