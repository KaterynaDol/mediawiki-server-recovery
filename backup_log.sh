#!/bin/bash
# MediaWiki recovery lab — temporary workaround pending logrotate setup.
# WARNING: This training script stops Apache and deletes log files even if
# archiving fails. Do not run it on a live server or a personal computer.

# Apache log directory and separate destination for compressed archives.
LOG_DIR="/var/log/httpd"
BACKUP_DIR="/home/ec2-user/Backup_LOG"

# Age threshold, not an archive count. With -mtime +3, files become
# eligible for removal after four full 24-hour periods.
MAX_BACKUP=3

# Use the server date (YYYYMMDD) and time (HH:MM:SS) in the archive name.
DATE=$(date '+%Y%m%d-%T')
# Build the full path to the new archive.
ARC_NAME="$BACKUP_DIR/http_log_$DATE.tar.gz"

# Create missing parent directories and accept an existing directory (-p).
mkdir -p "$BACKUP_DIR"

# Create (-c) a gzip-compressed (-z) archive at the specified path (-f).
tar -czf "$ARC_NAME" "$LOG_DIR"/

# Stop Apache with elevated privileges before removing the logs.
sudo service httpd stop
# Remove non-hidden entries (*) recursively (-r) without prompting (-f).
# This includes any entries written since the archive was created.
sudo rm -rf "$LOG_DIR"/*
# Restart Apache so it can create fresh log files.
sudo service httpd start

# Select regular files (-type f) matching the archive pattern (-name).
# Check modification age (-mtime) and run rm for each match (-exec).
# {} represents the matched path and \; ends the command.
find $BACKUP_DIR -type f -name "*.tar.gz" -mtime +"$MAX_BACKUP" -exec rm -rf {} \;
