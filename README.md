# Windows Daily Security Audit – PowerShell

A defensive PowerShell script designed for daily Windows endpoint security monitoring. It checks Windows Defender status, firewall configurations, failed Windows updates, startup programs, failed login attempts, and antivirus signature freshness.

The script automatically generates **TXT** and **HTML** security reports to help identify potential security issues and support daily blue-team operations.

## Key Security Checks

* **Windows Defender Status:** Verifies real-time protection and service health.
* **Antivirus Signature Freshness:** Checks when definitions were last updated.
* **Firewall Configurations:** Reviews active Windows Firewall profile states.
* **Failed Windows Updates:** Surfaces recent update installation errors.
* **Startup Programs:** Lists configured startup entries for endpoint visibility.
* **Failed Login Attempts:** Audits recent authentication failures in event logs.

## How to Use

1. Save the script as `Daily-Security-Audit.ps1`.
2. Open **PowerShell as Administrator**.
3. Navigate to the directory containing the script.
4. Run the following commands:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\Daily-Security-Audit.ps1
