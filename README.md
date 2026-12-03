Windows Daily Security Audit – PowerShell
Description

A defensive PowerShell script designed for daily Windows endpoint security monitoring. It checks Windows Defender status, firewall configurations, failed Windows updates, startup programs, failed login attempts, and antivirus signature freshness.

It automatically generates TXT and HTML security reports to help identify potential security issues and support daily blue-team operations.

How to Use
Save the script as Daily-Security-Audit.ps1.
Open PowerShell as Administrator.
Navigate to the directory containing the script.
Run:
powershell
Set-ExecutionPolicy -Scope Process Bypass
.\Daily-Security-Audit.ps1

Wait for the security checks to complete.
Find the generated reports in:

Desktop\Security-Reports\

The HTML report opens automatically, while the TXT report provides a plain-text summary.

Note: The execution policy change is temporary and applies only to the current PowerShell session.
