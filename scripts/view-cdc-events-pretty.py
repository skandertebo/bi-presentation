#!/usr/bin/env python3
"""
Pretty CDC Event Viewer
Consumes and formats CDC events from Kafka topics with color and structure
"""

import json
import sys
import subprocess
from datetime import datetime

# ANSI color codes
GREEN = '\033[92m'
YELLOW = '\033[93m'
RED = '\033[91m'
BLUE = '\033[94m'
CYAN = '\033[96m'
RESET = '\033[0m'
BOLD = '\033[1m'

def format_timestamp(ts_ms):
    """Convert millisecond timestamp to readable format"""
    if ts_ms:
        return datetime.fromtimestamp(ts_ms / 1000).strftime('%Y-%m-%d %H:%M:%S')
    return 'N/A'

def print_event(event_data, event_num):
    """Pretty print a CDC event"""
    try:
        # Parse JSON if it's a string
        if isinstance(event_data, str):
            event = json.loads(event_data)
        else:
            event = event_data
        
        payload = event.get('payload', {})
        operation = payload.get('op', 'unknown')
        source = payload.get('source', {})
        
        # Operation color
        op_colors = {
            'c': GREEN,    # Create
            'u': YELLOW,   # Update
            'd': RED,      # Delete
            'r': BLUE      # Read (snapshot)
        }
        op_names = {
            'c': 'CREATE/INSERT',
            'u': 'UPDATE',
            'd': 'DELETE',
            'r': 'READ (Snapshot)'
        }
        
        op_color = op_colors.get(operation, RESET)
        op_name = op_names.get(operation, operation)
        
        # Print header
        print(f"\n{BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━{RESET}")
        print(f"{BOLD}Event #{event_num}{RESET}")
        print(f"{op_color}{BOLD}Operation: {op_name}{RESET}")
        print(f"{CYAN}Table: {source.get('table', 'N/A')}{RESET}")
        print(f"Timestamp: {format_timestamp(source.get('ts_ms'))}")
        print(f"{BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━{RESET}")
        
        # Print BEFORE state (for updates and deletes)
        if payload.get('before'):
            print(f"\n{YELLOW}BEFORE:{RESET}")
            print(json.dumps(payload['before'], indent=2))
        
        # Print AFTER state (for creates and updates)
        if payload.get('after'):
            print(f"\n{GREEN}AFTER:{RESET}")
            print(json.dumps(payload['after'], indent=2))
        
        # For deletes, after is null
        if operation == 'd' and not payload.get('after'):
            print(f"\n{RED}Record was DELETED (tombstone event){RESET}")
        
    except json.JSONDecodeError:
        print(f"{RED}Error parsing JSON{RESET}")
        print(event_data)
    except Exception as e:
        print(f"{RED}Error: {e}{RESET}")

def consume_events(topic_name):
    """Consume events from Kafka topic"""
    print(f"{BOLD}{CYAN}📡 CDC Event Viewer{RESET}")
    print(f"Topic: {topic_name}")
    print(f"Press CTRL+C to stop\n")
    
    # Kafka consumer command
    cmd = [
        'docker', 'exec', '-i', 'kafka',
        'kafka-console-consumer',
        '--bootstrap-server', 'localhost:9092',
        '--topic', topic_name,
        '--from-beginning',
        '--property', 'print.value=true'
    ]
    
    try:
        process = subprocess.Popen(
            cmd,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            bufsize=1
        )
        
        event_count = 0
        for line in process.stdout:
            line = line.strip()
            if line:
                event_count += 1
                print_event(line, event_count)
        
    except KeyboardInterrupt:
        print(f"\n\n{GREEN}✅ Stopped viewing events{RESET}")
        print(f"Total events viewed: {event_count}")
    except Exception as e:
        print(f"{RED}Error: {e}{RESET}")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: ./view-cdc-events-pretty.py <table_name>")
        print("Example: ./view-cdc-events-pretty.py sales_transactions")
        sys.exit(1)
    
    table_name = sys.argv[1]
    topic_name = f"sales_db.sales_db.{table_name}"
    
    consume_events(topic_name)

