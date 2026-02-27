# Day 20 — Linux Process & Service Management Lab (WSL + VS Code)

This project demonstrates structured Linux process management and systemd service implementation within a WSL environment.

The objective was to build, monitor, manage, and validate a persistent service from manual execution to system-managed reliability.

---

## Project Scope

This lab covers:

- Manual background process execution
- Process inspection and lifecycle control
- Monitoring using `ps`, `pgrep`, and `htop`
- Priority adjustment using `renice`
- Controlled process termination
- systemd unit creation
- Service enablement and persistence
- Log inspection using `journalctl`
- Automatic restart validation after failure

This project focuses on operational correctness and service reliability fundamentals.

---

## Environment

- **WSL Ubuntu 22.04**
- **VS Code (Remote - WSL)**
- systemd enabled
- sudo privileges

---

## Repository Structure

```
day20-process-service-lab/
├── README.md
├── lab/
│   ├── app/
│   │   └── demo-worker.sh
│   └── systemd/
│       └── demo-worker.service
└── screenshots/
```

---

## Phase 1 — Manual Process Management

### 1. Worker Script Creation

A persistent worker script was created to simulate a long-running service:

- Writes heartbeat logs every 5 seconds
- Stores logs in `/var/log/demo-worker/`
- Runs continuously until stopped

Script path:

```
lab/app/demo-worker.sh
```

The script was made executable using:

```bash
chmod +x lab/app/demo-worker.sh
```

---

### 2. Background Execution

The script was launched manually in the background:

```bash
sudo ./lab/app/demo-worker.sh &
```

Verification:

```bash
ps aux | grep demo-worker
pgrep -af demo-worker
```

This confirmed process creation and PID assignment.

---

### 3. Monitoring Active Processes

System resource and process visibility was validated using:

```bash
top
htop
```

This demonstrated real-time CPU and memory observation.

---

### 4. Priority Adjustment

Process scheduling priority was adjusted using:

```bash
sudo renice -5 -p <PID>
```

Verification:

```bash
ps -o pid,ni,cmd -p <PID>
```

This confirmed the updated nice value.

---

### 5. Controlled Termination

Manual termination was validated using:

```bash
sudo pkill -f demo-worker.sh
```

Verification ensured the process was fully stopped.

---

## Phase 2 — Converting to a systemd Service

Manual execution is not production-ready.  
The script was converted into a system-managed service.

---

### 1. systemd Unit File Creation

Service definition stored in repository:

```
lab/systemd/demo-worker.service
```

Key configuration elements:

- `Type=simple`
- Absolute `ExecStart` path
- `Restart=always`
- `RestartSec=2`
- `WantedBy=multi-user.target`

---

### 2. Installing the Service

The unit file was copied into systemd:

```bash
sudo cp lab/systemd/demo-worker.service /etc/systemd/system/demo-worker.service
sudo systemctl daemon-reload
```

---

### 3. Enabling and Starting Service

```bash
sudo systemctl enable demo-worker
sudo systemctl start demo-worker
```

Validation:

```bash
sudo systemctl status demo-worker --no-pager
```

Expected state:

```
Active: active (running)
```

This confirms system-level service management.

---

## Logging and Observability

Two logging mechanisms were validated:

### 1. Application Log File

```bash
sudo tail -n 10 /var/log/demo-worker/worker.log
```

Confirms heartbeat writes.

---

### 2. systemd Journal Logs

```bash
sudo journalctl -u demo-worker --no-pager -n 30
```

Confirms service lifecycle logging at the system level.

---

## Reliability Validation — Automatic Restart

To validate restart policy:

```bash
sudo pkill -f demo-worker.sh
```

Then verify:

```bash
sudo systemctl status demo-worker --no-pager
```

The service returned to:

```
Active: active (running)
```

This confirms:

- `Restart=always` is functioning
- systemd is supervising the process
- Failure recovery is automatic

---

## Troubleshooting: ExecStart Path Resolution Error (Exit Code 127)

During initial configuration, the service failed with exit code `127`.

Root cause:

The dynamic path placeholder resolved incorrectly, causing systemd to reference a non-existent directory.

Resolution:

Replaced dynamic path with the correct absolute path:

```
ExecStart=/usr/bin/env bash /home/cloudmira/day20-process-service-lab/lab/app/demo-worker.sh
```

After:

```bash
sudo systemctl daemon-reload
sudo systemctl restart demo-worker
```

The service transitioned successfully to `active (running)`.

---

## Key Takeaways

This lab demonstrates:

- Process lifecycle control
- Service conversion using systemd
- Proper daemon reloading workflow
- Log validation and observability
- Restart policy enforcement
- Structured troubleshooting and correction

The project reflects practical Linux service reliability fundamentals.

---

## Cleanup (Optional)

To stop and remove service:

```bash
sudo systemctl stop demo-worker
sudo systemctl disable demo-worker
sudo rm -f /etc/systemd/system/demo-worker.service
sudo systemctl daemon-reload
sudo rm -rf /var/log/demo-worker
```

---

## Author

Modesta  
Cloud & DevOps Engineering