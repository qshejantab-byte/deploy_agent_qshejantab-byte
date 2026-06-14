#!/bin/bash

# ─────────────────────────────────────────────
#  Project Factory – Attendance Tracker Setup
# ─────────────────────────────────────────────

# ── 1. Get project name from user ──────────────
read -p "Enter a project name: " input

PROJECT_DIR="attendance_tracker_${input}"

# ── 3. TRAP – Handle Ctrl+C (SIGINT) ───────────
trap_handler() {
    echo ""
    echo "[INTERRUPTED] Caught SIGINT. Cleaning up..."

    ARCHIVE_NAME="attendance_tracker_${input}_archive"

    if [ -d "$PROJECT_DIR" ]; then
        tar -czf "${ARCHIVE_NAME}.tar.gz" "$PROJECT_DIR"
        echo "[TRAP] Archived incomplete project to ${ARCHIVE_NAME}.tar.gz"

        rm -rf "$PROJECT_DIR"
        echo "[TRAP] Removed incomplete directory: $PROJECT_DIR"
    fi

    echo "[TRAP] Exiting."
    exit 1
}

trap trap_handler SIGINT

# ── 1. Directory Architecture ──────────────────
echo ""
echo "[SETUP] Creating project directory structure..."

if [ -d "$PROJECT_DIR" ]; then
    echo "[WARNING] Directory '$PROJECT_DIR' already exists. Skipping creation."
else
    mkdir -p "$PROJECT_DIR/Helpers"
    mkdir -p "$PROJECT_DIR/reports"
    echo "[OK] Directories created."
fi

cat > "$PROJECT_DIR/attendance_checker.py" << 'PYEOF'
import csv
import json
import os
from datetime import datetime

def run_attendance_check():
    with open('Helpers/config.json', 'r') as f:
        config = json.load(f)
    
    if os.path.exists('reports/reports.log'):
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        os.rename('reports/reports.log', f'reports/reports_{timestamp}.log.archive')

    with open('Helpers/assets.csv', mode='r') as f, open('reports/reports.log', 'w') as log:
        reader = csv.DictReader(f)
        total_sessions = config['total_sessions']
        
        log.write(f"--- Attendance Report Run: {datetime.now()} ---\n")
        
        for row in reader:
            name = row['Names']
            email = row['Email']
            attended = int(row['Attendance Count'])
            
            attendance_pct = (attended / total_sessions) * 100
            
            message = ""
            if attendance_pct < config['thresholds']['failure']:
                message = f"URGENT: {name}, your attendance is {attendance_pct:.1f}%. You will fail this class."
            elif attendance_pct < config['thresholds']['warning']:
                message = f"WARNING: {name}, your attendance is {attendance_pct:.1f}%. Please be careful."
            
            if message:
                if config['run_mode'] == "live":
                    log.write(f"[{datetime.now()}] ALERT SENT TO {email}: {message}\n")
                    print(f"Logged alert for {name}")
                else:
                    print(f"[DRY RUN] Email to {email}: {message}")

if __name__ == "__main__":
    run_attendance_check()
PYEOF

cat > "$PROJECT_DIR/Helpers/assets.csv" << 'CSVEOF'
Names,Email,Attendance Count
CSVEOF

cat > "$PROJECT_DIR/Helpers/config.json" << 'JSONEOF'
{
    "thresholds": {
        "warning": 75,
        "failure": 50
    },
    "run_mode": "live",
    "total_sessions": 15
}
JSONEOF

touch "$PROJECT_DIR/reports/reports.log"

echo "[OK] All files created."

# ── 2. Dynamic Configuration (Stream Editing) ──
echo ""
read -p "Do you want to update the attendance thresholds? (yes/no): " update_choice

if [ "$update_choice" = "yes" ]; then

    read -p "Enter Warning threshold % (default 75): " warn_val
    if [ -z "$warn_val" ]; then
        warn_val=75
    fi

    read -p "Enter Failure threshold % (default 50): " fail_val
    if [ -z "$fail_val" ]; then
        fail_val=50
    fi

    if ! [[ "$warn_val" =~ ^[0-9]+$ ]] || ! [[ "$fail_val" =~ ^[0-9]+$ ]]; then
        echo "[ERROR] Thresholds must be numeric. Keeping defaults."
    else
        sed -i "s/\"warning\": [0-9]*/\"warning\": $warn_val/" "$PROJECT_DIR/Helpers/config.json"
        sed -i "s/\"failure\": [0-9]*/\"failure\": $fail_val/" "$PROJECT_DIR/Helpers/config.json"
        echo "[OK] config.json updated: warning=$warn_val%, failure=$fail_val%"
    fi

else
    echo "[INFO] Keeping default thresholds (warning: 75%, failure: 50%)."
fi

# ── 4. Environment Validation (Health Check) ───
echo ""
echo "[HEALTH CHECK] Verifying environment..."

if python3 --version > /dev/null 2>&1; then
    PYTHON_VERSION=$(python3 --version)
    echo "[OK] Python3 is installed: $PYTHON_VERSION"
else
    echo "[WARNING] python3 is not installed on this system."
fi

echo ""
echo "[HEALTH CHECK] Verifying directory structure..."

STRUCTURE_OK=true

for path in \
    "$PROJECT_DIR/attendance_checker.py" \
    "$PROJECT_DIR/Helpers/assets.csv" \
    "$PROJECT_DIR/Helpers/config.json" \
    "$PROJECT_DIR/reports/reports.log"
do
    if [ -e "$path" ]; then
        echo "[OK] Found: $path"
    else
        echo "[MISSING] $path"
        STRUCTURE_OK=false
    fi
done

if [ "$STRUCTURE_OK" = true ]; then
    echo ""
    echo "[SUCCESS] Project '$PROJECT_DIR' is ready to use."
else
    echo ""
    echo "[WARNING] Some files are missing. Please review the setup."
fi
