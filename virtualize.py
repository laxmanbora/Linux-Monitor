#!/usr/bin/env python3
import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.dates as mdates
import psutil
from plyer import notification
from datetime import datetime

LOG_FILE = "logs/health.log"
REPORT_FILE = "logs/daily_report.log"

# -------------------------------
# 1️⃣ Real-Time System Check
# -------------------------------
cpu = psutil.cpu_percent(interval=1)
memory = psutil.virtual_memory().percent
disk = psutil.disk_usage('/').percent

if cpu > 80 or memory > 80 or disk > 90:
    notification.notify(
        title="⚠️ System Alert!",
        message=f"High Usage Detected:\nCPU: {cpu}% | Memory: {memory}% | Disk: {disk}%",
        timeout=5
    )

# -------------------------------
# 2️⃣ Visualize Health Log (Time-based Trends)
# -------------------------------
try:
    df = pd.read_csv(LOG_FILE, sep=' ', header=None, names=[
        "Date", "Time", "CPU", "CPU_Usage", "Memory", "Mem_Usage", "Disk", "Disk_Usage"
    ])

    df["Datetime"] = pd.to_datetime(df["Date"] + " " + df["Time"])
    df["CPU_Usage"] = df["CPU_Usage"].str.replace('%', '', regex=False).astype(float)
    df["Mem_Usage"] = df["Mem_Usage"].str.replace('%', '', regex=False).astype(float)
    df["Disk_Usage"] = df["Disk_Usage"].str.replace('%', '', regex=False).astype(float)

    plt.figure(figsize=(10, 6))
    plt.plot(df["Datetime"], df["CPU_Usage"], label="CPU (%)", linewidth=2)
    plt.plot(df["Datetime"], df["Mem_Usage"], label="Memory (%)", linewidth=2)
    plt.plot(df["Datetime"], df["Disk_Usage"], label="Disk (%)", linewidth=2)

    plt.title("System Resource Usage Over Time", fontsize=14)
    plt.xlabel("Time")
    plt.ylabel("Usage (%)")
    plt.legend()
    plt.grid(True)
    plt.tight_layout()
    plt.gca().xaxis.set_major_formatter(mdates.DateFormatter("%H:%M"))
    plt.show()

except Exception as e:
    print(f"⚠️ Error reading {LOG_FILE}: {e}")

# -------------------------------
# 3️⃣ Visualize Daily Report (Daily Averages)
# -------------------------------
try:
    report = pd.read_csv(REPORT_FILE, sep=' ', header=None, names=[
        "Date", "CPU", "Avg_CPU", "Memory", "Avg_Mem", "Disk", "Avg_Disk"
    ])

    report["Date"] = pd.to_datetime(report["Date"], errors='coerce')
    report["Avg_CPU"] = report["Avg_CPU"].astype(str).str.replace('%', '', regex=False).astype(float)
    report["Avg_Mem"] = report["Avg_Mem"].astype(str).str.replace('%', '', regex=False).astype(float)
    report["Avg_Disk"] = report["Avg_Disk"].astype(str).str.replace('%', '', regex=False).astype(float)

    plt.figure(figsize=(10, 6))
    plt.plot(report["Date"], report["Avg_CPU"], marker='o', label="Avg CPU (%)", linewidth=2)
    plt.plot(report["Date"], report["Avg_Mem"], marker='o', label="Avg Memory (%)", linewidth=2)
    plt.plot(report["Date"], report["Avg_Disk"], marker='o', label="Avg Disk (%)", linewidth=2)

    plt.title("Daily Average System Usage", fontsize=14)
    plt.xlabel("Date")
    plt.ylabel("Average Usage (%)")
    plt.legend()
    plt.grid(True)
    plt.tight_layout()
    plt.show()

except FileNotFoundError:
    print("ℹ️ No daily_report.log found yet.")
