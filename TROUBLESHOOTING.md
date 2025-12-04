# 🔧 Troubleshooting Guide

## Common Issues and Solutions

### Issue: Kafka Won't Start (ConfluentMetricsReporter Error)

**Symptoms:**
- `docker-compose ps` shows Kafka as exited
- Logs show: `Class io.confluent.metrics.reporter.ConfluentMetricsReporter cannot be found`
- Debezium can't connect to Kafka

**Cause:**
The docker-compose.yml was configured with Confluent-specific metrics that aren't available in the standard Kafka image.

**Solution:**
This has been fixed in the current `docker-compose.yml`. If you encounter this:

```bash
# Stop everything
docker-compose down

# Start again (with fixed config)
docker-compose up -d
```

The fix removed these lines from Kafka environment:
- `KAFKA_METRIC_REPORTERS`
- `KAFKA_CONFLUENT_METRICS_REPORTER_*`
- `KAFKA_CONFLUENT_SUPPORT_CUSTOMER_ID`

---

### Issue: Register Connector Script Hangs Forever

**Symptoms:**
- `./scripts/register-connector.sh` shows "Waiting for Debezium..." forever
- Never proceeds to registration

**Cause:**
Kafka or Debezium service is not running.

**Solution:**

1. **Check all services are running:**
```bash
docker-compose ps
```
All 5 services should show "Up" status.

2. **Check Debezium is accessible:**
```bash
curl http://localhost:8083/
```
Should return JSON with version info.

3. **If Kafka/Debezium are down, restart:**
```bash
docker-compose down
docker-compose up -d
sleep 30  # Wait for services to initialize
```

---

### Issue: Connector Registration Returns 409 Conflict

**Symptoms:**
```
{"error_code":409,"message":"Connector sales-mysql-connector already exists"}
```

**Cause:**
The connector was already registered in a previous attempt.

**Solution:**
This is actually **not an error**! The connector already exists and is working.

**To verify:**
```bash
curl -s http://localhost:8083/connectors/sales-mysql-connector/status | jq
```

Should show `"state": "RUNNING"`.

**To delete and re-register:**
```bash
curl -X DELETE http://localhost:8083/connectors/sales-mysql-connector
./scripts/register-connector.sh
```

---

### Issue: No CDC Events in Kafka

**Symptoms:**
- Connector is RUNNING
- But no events appear in Kafka topics
- Topics are empty

**Possible Causes & Solutions:**

#### 1. MySQL Binlog Not Enabled
```bash
docker exec mysql mysql -uroot -pdebezium -e "SHOW VARIABLES LIKE 'log_bin';"
```
Should show: `log_bin = ON`

If not, the docker-compose.yml MySQL command section needs binlog configuration (already included).

#### 2. No Database Changes Yet
CDC only captures changes. Run the demo:
```bash
./scripts/demo-insert.sh
```

#### 3. Connector Snapshot Not Complete
Wait 1-2 minutes after registration for initial snapshot to complete.

```bash
# Check connector status
curl -s http://localhost:8083/connectors/sales-mysql-connector/status | jq
```

---

### Issue: "the input device is not a TTY" Error

**Symptoms:**
Scripts fail with: `the input device is not a TTY`

**Cause:**
Scripts were using `docker exec -it` which requires an interactive terminal.

**Solution:**
This has been fixed. Scripts now use `docker exec` (without `-it`).

If you still see this, update the script:
```bash
# Change from:
docker exec -it kafka ...

# To:
docker exec kafka ...
```

---

### Issue: Port Already in Use

**Symptoms:**
```
Error: bind: address already in use
```

**Solution:**

1. **Find what's using the port:**
```bash
lsof -i :3306   # MySQL
lsof -i :9092   # Kafka
lsof -i :8083   # Debezium
lsof -i :9000   # Kafdrop
```

2. **Stop the conflicting service or change ports in docker-compose.yml**

3. **Or stop everything and restart:**
```bash
docker-compose down
docker-compose up -d
```

---

### Issue: Services Keep Restarting

**Symptoms:**
`docker-compose ps` shows services restarting constantly.

**Solution:**

1. **Check logs for specific service:**
```bash
docker-compose logs kafka
docker-compose logs debezium
docker-compose logs mysql
```

2. **Common causes:**
   - Insufficient memory (need 8GB RAM)
   - Port conflicts
   - Configuration errors

3. **Try clean restart:**
```bash
docker-compose down -v  # Remove volumes
docker-compose up -d
```

---

### Issue: MySQL Connection Refused

**Symptoms:**
- Can't connect to MySQL
- Demo scripts fail with connection errors

**Solution:**

1. **Wait for MySQL to fully initialize (30-60 seconds after start)**

2. **Check MySQL is running:**
```bash
docker-compose ps mysql
```

3. **Test connection:**
```bash
docker exec mysql mysql -uroot -pdebezium -e "SELECT 1;"
```

4. **Check MySQL logs:**
```bash
docker-compose logs mysql
```

---

### Issue: Debezium Can't Connect to MySQL

**Symptoms:**
Connector status shows errors about MySQL connection.

**Solution:**

1. **Verify MySQL binlog is enabled:**
```bash
docker exec mysql mysql -uroot -pdebezium -e "SHOW VARIABLES LIKE 'log_bin';"
```

2. **Check MySQL user permissions:**
```bash
docker exec mysql mysql -uroot -pdebezium -e "SHOW GRANTS FOR 'root'@'%';"
```

3. **Verify network connectivity:**
```bash
docker exec debezium ping -c 3 mysql
```

---

### Issue: Kafdrop Shows No Topics

**Symptoms:**
- Open http://localhost:9000
- No topics visible or empty list

**Solution:**

1. **Wait 1-2 minutes after connector registration**
   Topics are created automatically when connector starts.

2. **Check Kafka is running:**
```bash
docker-compose ps kafka
```

3. **List topics from command line:**
```bash
./scripts/list-topics.sh
```

4. **If no topics, re-register connector:**
```bash
curl -X DELETE http://localhost:8083/connectors/sales-mysql-connector
./scripts/register-connector.sh
```

---

### Issue: Python Script Fails (view-cdc-events-pretty.py)

**Symptoms:**
```
./scripts/view-cdc-events-pretty.py: command not found
```
or Python import errors.

**Solution:**

1. **Make script executable:**
```bash
chmod +x ./scripts/view-cdc-events-pretty.py
```

2. **Use Python 3:**
```bash
python3 ./scripts/view-cdc-events-pretty.py sales_transactions
```

3. **Use simple viewer instead:**
```bash
./scripts/view-cdc-events.sh sales_transactions
```

---

### Issue: Demo Scripts Don't Execute

**Symptoms:**
```
Permission denied: ./scripts/demo-insert.sh
```

**Solution:**
```bash
chmod +x ./scripts/*.sh
```

---

### Issue: High CPU or Memory Usage

**Symptoms:**
- Computer slows down
- Docker uses too much resources

**Solution:**

1. **Check resource usage:**
```bash
docker stats
```

2. **Stop services when not in use:**
```bash
docker-compose down
```

3. **Reduce Kafka/Zookeeper memory in docker-compose.yml:**
Add environment variables:
```yaml
kafka:
  environment:
    KAFKA_HEAP_OPTS: "-Xmx512M -Xms512M"
```

---

### Issue: Data Not Persisting

**Symptoms:**
- After restart, all data is gone
- Need to run demos again

**Cause:**
This is expected behavior. MySQL data is in a Docker volume.

**Solution:**

**To keep data:**
```bash
docker-compose down  # Keeps volumes
```

**To delete all data:**
```bash
docker-compose down -v  # Removes volumes
```

---

## Quick Diagnostic Commands

### Check Everything is Running
```bash
docker-compose ps
```
Should show 5 services: mysql, kafka, zookeeper, debezium, kafdrop

### Check Debezium
```bash
curl http://localhost:8083/
```

### Check Connector Status
```bash
curl -s http://localhost:8083/connectors/sales-mysql-connector/status | jq
```

### List Kafka Topics
```bash
./scripts/list-topics.sh
```

### View Recent Logs
```bash
docker-compose logs --tail=50 kafka
docker-compose logs --tail=50 debezium
docker-compose logs --tail=50 mysql
```

### Test MySQL Connection
```bash
docker exec mysql mysql -uroot -pdebezium sales_db -e "SELECT COUNT(*) FROM customers;"
```

---

## Complete Reset (Nuclear Option)

If nothing works, do a complete reset:

```bash
# Stop everything
docker-compose down -v

# Remove any orphaned containers
docker container prune -f

# Remove any orphaned networks
docker network prune -f

# Start fresh
docker-compose up -d

# Wait for initialization
sleep 30

# Register connector
./scripts/register-connector.sh

# Run demo
./scripts/demo-insert.sh
```

---

## Getting Help

### Check Logs First
```bash
docker-compose logs [service_name]
```

### Verify Configuration
- Review `docker-compose.yml`
- Check connector config in `scripts/register-connector.sh`

### Test Individual Components
1. MySQL: `docker exec mysql mysql -uroot -pdebezium -e "SELECT 1;"`
2. Kafka: `./scripts/list-topics.sh`
3. Debezium: `curl http://localhost:8083/`
4. Kafdrop: Open http://localhost:9000 in browser

### External Resources
- [Debezium Documentation](https://debezium.io/documentation/)
- [Kafka Documentation](https://kafka.apache.org/documentation/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)

---

## Prevention Tips

1. **Always wait 30 seconds after `docker-compose up -d`** before registering connector
2. **Check `docker-compose ps`** before running demos
3. **Use `docker-compose down`** (not `down -v`) to preserve data between restarts
4. **Monitor logs** if something seems wrong: `docker-compose logs -f`
5. **Ensure 8GB RAM available** for Docker

---

*Most issues are resolved by: `docker-compose down && docker-compose up -d && sleep 30`*

