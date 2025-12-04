# ⚡ Quick Start Guide

## 🚀 Get Running in 5 Minutes

### Step 1: Start Services (1 minute)
```bash
docker-compose up -d
```
Wait 30 seconds for services to initialize.

### Step 2: Register CDC Connector (1 minute)
```bash
./scripts/register-connector.sh
```

### Step 3: Run Demo (1 minute)
```bash
./scripts/demo-all.sh
```

### Step 4: View Events (2 minutes)

**Option A: Web UI (Recommended)**
Open browser: http://localhost:9000
- Click on topic: `sales_db.sales_db.sales_transactions`
- View messages

**Option B: Command Line**
```bash
./scripts/view-cdc-events.sh sales_transactions
```

**Option C: Pretty Viewer**
```bash
./scripts/view-cdc-events-pretty.py sales_transactions
```

---

## ✅ Verify Everything Works

### Check Services
```bash
docker-compose ps
```
Should show 5 services "Up"

### Check Connector
```bash
./scripts/check-connector-status.sh
```
Should show `"state": "RUNNING"`

### Check Topics
```bash
./scripts/list-topics.sh
```
Should show topics like `sales_db.sales_db.*`

---

## 🎯 Common Commands

| Action | Command |
|--------|---------|
| Start services | `docker-compose up -d` |
| Stop services | `docker-compose down` |
| View logs | `docker-compose logs -f [service]` |
| Run demo | `./scripts/demo-all.sh` |
| View events | `./scripts/view-cdc-events.sh [table]` |
| Query DB | `./scripts/query-database.sh` |
| Open UI | http://localhost:9000 |

---

## 🐛 Quick Troubleshooting

**Problem**: Services won't start
**Solution**: 
```bash
docker-compose down
docker-compose up -d
```

**Problem**: Connector fails
**Solution**: 
```bash
# Wait 1 minute, then retry
./scripts/register-connector.sh
```

**Problem**: No events in Kafka
**Solution**: 
1. Check connector status
2. Run demo again
3. Wait 30 seconds

---

## 📚 Next Steps

1. Read full [README.md](README.md)
2. Review [PRESENTATION_GUIDE.md](PRESENTATION_GUIDE.md)
3. Practice the demo 2-3 times
4. Customize for your use case

---

## 🆘 Need Help?

Check the full README for:
- Detailed troubleshooting
- Architecture explanation
- Business use cases
- Advanced configurations

