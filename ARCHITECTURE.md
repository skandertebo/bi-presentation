# 🏗️ CDC Architecture Details

## 📊 Complete System Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          CDC DEMO ARCHITECTURE                           │
└─────────────────────────────────────────────────────────────────────────┘

┌──────────────────┐
│   Application    │  
│   (Your Apps)    │  ← Zero changes needed!
└────────┬─────────┘
         │ Write operations
         ▼
┌─────────────────────────────────────────────────────────┐
│                      MySQL Database                     │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │ Customers   │  │ Transactions │  │  Inventory   │  │
│  └─────────────┘  └──────────────┘  └──────────────┘  │
│                                                         │
│                    MySQL Binlog 📝                      │
│              (Transaction Log - automatic)              │
└────────────────────────┬────────────────────────────────┘
                         │ Reads binlog
                         │ (no impact on app performance)
                         ▼
┌─────────────────────────────────────────────────────────┐
│                  Debezium Connect                       │
│              (CDC Engine - Change Capture)              │
│                                                         │
│  ┌─────────────────────────────────────────────────┐  │
│  │   MySQL Connector                               │  │
│  │   - Reads binlog continuously                   │  │
│  │   - Captures INSERT/UPDATE/DELETE               │  │
│  │   - Includes before/after values                │  │
│  │   - Tracks schema changes                       │  │
│  └─────────────────────────────────────────────────┘  │
└────────────────────────┬────────────────────────────────┘
                         │ Publishes events
                         ▼
┌─────────────────────────────────────────────────────────┐
│                      Apache Kafka                       │
│              (Message Streaming Platform)               │
│                                                         │
│  Topics (one per table):                               │
│  ┌──────────────────────────────────────────────────┐ │
│  │ sales_db.sales_db.customers                      │ │
│  │ sales_db.sales_db.transactions                   │ │
│  │ sales_db.sales_db.inventory                      │ │
│  └──────────────────────────────────────────────────┘ │
│                                                         │
│  Each message contains:                                │
│  - Operation type (INSERT/UPDATE/DELETE)               │
│  - Before state (for UPDATE/DELETE)                    │
│  - After state (for INSERT/UPDATE)                     │
│  - Timestamp and metadata                              │
└────────────────────────┬────────────────────────────────┘
                         │ Consumed by...
                         ▼
┌──────────────────────────────────────────────────────────────┐
│                        Consumers                             │
│  (Multiple consumers can read the same events in parallel)  │
└──────────────────────────────────────────────────────────────┘
         │              │              │              │
         ▼              ▼              ▼              ▼
┌──────────────┐ ┌────────────┐ ┌───────────┐ ┌──────────────┐
│ Data Warehouse│ │ BI Tools  │ │ Data Lake │ │  ML Models   │
│               │ │           │ │           │ │              │
│ - Snowflake   │ │ - Tableau │ │ - S3      │ │ - Fraud Det. │
│ - BigQuery    │ │ - Power BI│ │ - HDFS    │ │ - Recommend. │
│ - Redshift    │ │ - Looker  │ │           │ │ - Scoring    │
└──────────────┘ └────────────┘ └───────────┘ └──────────────┘
```

---

## 🔄 Data Flow Example: New Sale Transaction

### Step-by-Step Flow

**1. User Action**
```
Customer completes purchase on website
```

**2. Application Insert**
```sql
INSERT INTO sales_transactions 
(customer_id, product_name, quantity, unit_price, total_amount)
VALUES (123, 'Laptop', 1, 999.99, 999.99);
```

**3. MySQL Writes to Binlog (Automatic)**
```
[Binlog Entry]
- Event Type: INSERT
- Table: sales_transactions
- Data: {customer_id: 123, product_name: "Laptop", ...}
- Timestamp: 2025-01-15 10:23:45.123
- Position: mysql-bin.000042:1234567
```

**4. Debezium Reads Binlog (~1-10ms latency)**
```json
{
  "schema": {...},
  "payload": {
    "op": "c",
    "source": {
      "table": "sales_transactions",
      "ts_ms": 1705318425123
    },
    "before": null,
    "after": {
      "transaction_id": 789,
      "customer_id": 123,
      "product_name": "Laptop",
      "quantity": 1,
      "unit_price": 999.99,
      "total_amount": 999.99,
      "status": "COMPLETED"
    }
  }
}
```

**5. Kafka Stores Event (Durable)**
```
Topic: sales_db.sales_db.sales_transactions
Partition: 0
Offset: 42567
Retention: 7 days (configurable)
```

**6. Consumers Process Event (Parallel)**

**Consumer 1: Data Warehouse**
```
Snowflake receives event
→ Inserts into analytics.sales_transactions
→ Real-time reporting ready
```

**Consumer 2: BI Dashboard**
```
Power BI refreshes
→ Sales chart updates
→ Shows new transaction immediately
```

**Consumer 3: Fraud Model**
```
ML model scores transaction
→ Risk score: 0.02 (low)
→ No alert needed
```

**Total latency**: 100-500ms from MySQL insert to all consumers

---

## 🔍 Event Structure Deep Dive

### CREATE Event (INSERT)

```json
{
  "payload": {
    "op": "c",  // c = create (INSERT)
    "before": null,  // No previous state for INSERTs
    "after": {
      "customer_id": 123,
      "first_name": "John",
      "last_name": "Doe",
      "email": "john@example.com"
    },
    "source": {
      "version": "2.5.0",
      "connector": "mysql",
      "name": "sales_db",
      "ts_ms": 1705318425123,  // Event timestamp
      "db": "sales_db",
      "table": "customers"
    },
    "ts_ms": 1705318425456  // Debezium processing time
  }
}
```

### UPDATE Event

```json
{
  "payload": {
    "op": "u",  // u = update
    "before": {
      "customer_id": 123,
      "email": "john@example.com",
      "city": "New York"
    },
    "after": {
      "customer_id": 123,
      "email": "john.doe@example.com",  // Changed
      "city": "Los Angeles"  // Changed
    },
    "source": {
      "table": "customers",
      "ts_ms": 1705318500123
    }
  }
}
```

### DELETE Event

```json
{
  "payload": {
    "op": "d",  // d = delete
    "before": {
      "transaction_id": 789,
      "customer_id": 123,
      "total_amount": 999.99
    },
    "after": null,  // No after state for DELETEs
    "source": {
      "table": "sales_transactions",
      "ts_ms": 1705318600123
    }
  }
}
```

**Note**: A second "tombstone" event with null value is also sent to enable log compaction.

---

## 🎛️ Component Details

### MySQL Configuration

**Required Settings:**
```ini
server-id = 1
log-bin = mysql-bin
binlog-format = ROW          # Captures full row data
binlog-row-image = FULL      # Include all columns
expire-logs-days = 10        # Binlog retention
gtid-mode = ON               # Global Transaction IDs
```

**Why these settings?**
- `binlog-format=ROW`: Captures actual data changes (vs just SQL statements)
- `binlog-row-image=FULL`: Includes all columns, even unchanged ones
- `gtid-mode=ON`: Enables reliable replication and recovery

### Debezium Connector

**Key Configuration:**
```json
{
  "connector.class": "io.debezium.connector.mysql.MySqlConnector",
  "snapshot.mode": "initial",
  "database.include.list": "sales_db",
  "table.include.list": "sales_db.sales_transactions,sales_db.customers",
  "schema.history.internal.kafka.topic": "schema-changes.sales_db"
}
```

**Snapshot Modes:**
- `initial`: Read all existing data first, then stream changes
- `schema_only`: Skip existing data, only capture new changes
- `never`: No snapshot, start from current position

### Kafka Topics

**Naming Convention:**
```
{connector.topic.prefix}.{database}.{table}
Example: sales_db.sales_db.customers
```

**Partition Strategy:**
- By default: Uses primary key for partitioning
- Ensures ordering for same entity
- Allows parallel processing

**Retention:**
- Default: 7 days
- Configurable: 1 hour to forever
- Log compaction available for "state" topics

---

## 🔒 Guarantees & Reliability

### At-Least-Once Delivery
- Every database change is captured
- May receive duplicate events (rare)
- Consumers should be idempotent

### Ordering Guarantees
- Changes to same row are ordered
- Changes across rows may be reordered
- Use Kafka partitioning for ordering

### Fault Tolerance

**MySQL Fails:**
```
Debezium waits and reconnects
→ Resumes from last binlog position
→ No data loss
```

**Debezium Fails:**
```
Kafka Connect restarts connector
→ Uses stored offset in Kafka
→ Continues from last position
→ No data loss
```

**Kafka Fails:**
```
Debezium retries until Kafka available
→ Buffering happens in Kafka
→ No data loss (if proper replication configured)
```

---

## 📈 Scalability Considerations

### MySQL Side
- Minimal impact: Only reads binlog
- No table scans or queries
- Network bandwidth: ~1-10 KB per event

### Debezium Side
- Stateless: Can run multiple instances
- One connector per database
- CPU: Low (event serialization only)
- Memory: Buffers for schema history

### Kafka Side
- Horizontal scaling: Add brokers
- Partitioning: Parallel consumers
- Throughput: Millions of events/sec
- Storage: Depends on retention policy

### Typical Numbers
| Metric | Small | Medium | Large |
|--------|-------|--------|-------|
| DB Changes/sec | 10 | 1,000 | 100,000 |
| Event size | 1 KB | 2 KB | 5 KB |
| Kafka throughput | 10 KB/s | 2 MB/s | 500 MB/s |
| Latency | 100ms | 200ms | 500ms |

---

## 🛡️ Security

### Encryption
- **In Transit**: TLS for MySQL, Debezium, Kafka
- **At Rest**: Kafka encryption available
- **Binlog**: Consider encrypted backups

### Access Control
- **MySQL**: Read-only user for Debezium
- **Kafka**: ACLs per topic
- **Debezium**: Authentication to Connect API

### Sensitive Data
- **Option 1**: Filter fields in connector config
- **Option 2**: Mask/hash in Kafka Streams
- **Option 3**: Encrypt at application layer

---

## 🔄 Schema Evolution

### Adding Column to MySQL Table
```sql
ALTER TABLE customers ADD COLUMN phone VARCHAR(20);
```

**What Happens:**
1. Debezium detects schema change
2. Publishes to schema history topic
3. New events include `phone` field
4. Old events don't have `phone` (null)

**Consumer Handling:**
- Schema registry (Avro/Protobuf): Automatic
- JSON: Consumers must handle missing fields

### Renaming Column
**Problem**: Breaking change for consumers

**Solution**:
1. Add new column
2. Migrate data
3. Update consumers
4. Drop old column

---

## 🎯 Monitoring & Observability

### Key Metrics to Monitor

**Debezium:**
- `NumberOfEventsProcessed`: Events captured
- `MilliSecondsBehindSource`: Replication lag
- `NumberOfErroneousEvents`: Errors

**Kafka:**
- Topic lag: How far behind consumers are
- Throughput: Messages/sec per topic
- Disk usage: Topic retention impact

**MySQL:**
- Binlog size and retention
- Replication lag (if applicable)
- Connection count

### Alerting Thresholds
- Lag > 10 seconds: Warning
- Lag > 60 seconds: Critical
- Connector down: Critical
- Schema change detected: Info

---

## 🚀 Deployment Options

### Option 1: Docker Compose (This Demo)
**Pros:**
- Easy to set up
- Good for development/testing
- All-in-one

**Cons:**
- Not production-ready
- Single point of failure
- Limited scalability

### Option 2: Kubernetes
**Pros:**
- Production-ready
- Auto-scaling
- High availability

**Cons:**
- Complex setup
- Requires K8s knowledge

### Option 3: Managed Services
**AWS:**
- RDS for MySQL
- MSK for Kafka
- ECS/EKS for Debezium

**Confluent Cloud:**
- Managed Kafka
- Managed Connectors
- Pay-as-you-go

**Pros:** Fully managed, easy scaling
**Cons:** Higher cost

---

## 📚 Further Reading

- [Debezium Architecture](https://debezium.io/documentation/reference/architecture.html)
- [Kafka Internals](https://kafka.apache.org/documentation/#design)
- [MySQL Binlog Format](https://dev.mysql.com/doc/refman/8.0/en/binary-log.html)
- [CDC Design Patterns](https://martinfowler.com/articles/patterns-of-distributed-systems/)

---

*This architecture supports millions of events per day with < 1 second latency! 🚀*

