# deploy_agent_qshejantab-byte

## Project: Automated Project Bootstrapping & Process Management

This repository contains `setup_project.sh`, a shell script that automates the creation of a Student Attendance Tracker workspace.

## How to Run the Script

1. Clone the repository:
   git clone https://github.com/qshejantab-byte/deploy_agent_qshejantab-byte.git
   cd deploy_agent_qshejantab-byte

2. Make the script executable:
   chmod +x setup_project.sh

3. Run the script:
   ./setup_project.sh

4. When prompted, enter a project name (e.g. v1). The script will create the following structure:
   attendance_tracker_{name}/
   ├── attendance_checker.py
   ├── Helpers/
   │   ├── assets.csv
   │   └── config.json
   └── reports/
       └── reports.log

5. The script will ask if you want to update the attendance thresholds (Warning and Failure). Enter numeric values or press Enter to keep the defaults (75% and 50%).

6. The script will verify that Python3 is installed and confirm all files were created successfully.

## How to Trigger the Archive Feature

While the script is running, press Ctrl+C at any point.

The script will:
- Catch the interrupt signal (SIGINT)
- Bundle the incomplete project directory into a .tar.gz archive named attendance_tracker_{name}_archive.tar.gz
- Delete the incomplete directory to keep the workspace clean
- Exit safely

## Run-Through Video

Watch the walkthrough video here: https://www.loom.com/share/805e56975e3a4076beab438ee044be4f
