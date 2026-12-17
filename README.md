# MediaWiki Server Recovery

An incident response exercise from the Linux & Git course at IT Career Hub, December 2026.

Apache was running on an AWS EC2 instance, but visitors saw a MediaWiki configuration error instead of the home page. We restored access and reduced disk usage from **100% to 31%**.

## My contribution

I worked with the group to diagnose the incident and propose recovery steps. Our instructor ran the commands on the shared server. I independently wrote the [incident postmortem (in Russian)](postmortem.txt), documenting the evidence, recovery steps and recommendations.

## How we restored access

1. **Confirmed the failure.** MediaWiki reported that `$wgServer` was missing. Restarting Apache did not resolve the error.
2. **Freed disk space.** While preparing to restore the configuration, Bash reported that it could not create a temporary file. We used `df`, `find` and `du` to identify a 7 GB access log on the 10 GB root filesystem. Removing it freed enough space to continue. We did not preserve the log for analysis, so the cause of its growth remains unknown.
3. **Restored the configuration.** The active `LocalSettings.php` was empty. We restored it from a backup, then traced a redirect to an outdated public IP address in the backup.
4. **Verified recovery.** We updated `$wgServer` to match the lab server's current address and protocol, restarted Apache and confirmed that the MediaWiki home page loaded.

## Log management

We found a cron job that archived the log directory every minute and wrote the archives back into that directory. This allowed older archives to be included in subsequent backups. We disabled the job and tested a temporary [Bash script](backup_log.sh) manually and through cron. We then scheduled it for 03:05 UTC daily.

**Lab use only.** The script stops Apache and deletes log files even if archiving fails. It can cause downtime and data loss. Do not run it on a live server.

## Recommendations

- Have the system administrator configure and verify `logrotate`, then disable the temporary cron job and remove the script.
- Monitor disk usage and alert on unexpected log growth. Preserve logs for investigation before cleanup.
- Use a domain name with HTTPS and a stable endpoint, such as an AWS Elastic IP, to avoid redirects to an outdated address.
