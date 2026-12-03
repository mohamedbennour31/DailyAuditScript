🛡️ Windows Daily Security Audit

!PowerShell !Platform !Purpose !Status

A lightweight PowerShell-based security auditing tool designed to perform daily Windows endpoint security checks.

The script automates several defensive security checks and generates detailed TXT and HTML reports, helping Blue Team analysts identify potential security weaknesses and monitor endpoint security posture.

🚀 Features

The script performs the following security checks:

🛡️ Windows Defender Status – Checks antivirus and real-time protection status.
🔥 Windows Firewall – Identifies disabled firewall profiles.
🔄 Windows Updates – Detects failed Windows update events.
🚨 Startup Programs – Lists programs configured to run at startup for manual review.
🔐 Failed Login Attempts – Reviews unsuccessful authentication events (Event ID 4625).
🦠 Antivirus Signatures – Checks antivirus signature freshness.
📊 Automated Reporting – Generates TXT and HTML security reports.
⚙️ Requirements
Windows 10 / Windows 11
Windows PowerShell 5.1 or later
Administrator privileges recommended
Windows Defender enabled for Defender-specific checks
📥 Installation

Clone the repository:

bash
git clone https://github.com/mohamedbennour31/DailyAuditScript.git


Navigate to the project directory:

powershell
cd DailyAuditScript

▶️ Usage

1. Open PowerShell as Administrator.

2. Temporarily allow script execution in the current session:

powershell
Set-ExecutionPolicy -Scope Process Bypass


3. Execute the script:

powershell
.\Daily-Security-Audit.ps1


4. Wait for the security audit to complete.

📊 Reports

The script automatically creates a Security-Reports directory on your Desktop.

Two reports are generated:

Report	Description
.txt	Plain-text security audit results
.html	Formatted HTML report with color-coded findings

The HTML report opens automatically after execution.

⚠️ Important Notes
The execution policy change is temporary and applies only to the current PowerShell session.
Administrator privileges are recommended for accessing Windows Security event logs.
Startup programs are listed for manual investigation; they are not automatically classified as malicious.
The script performs read-only security checks and does not automatically modify system configurations.
Some checks may return incomplete results depending on system permissions and available event logs.
🎯 Project Objective

This project was developed as a practical Blue Team exercise to explore Windows endpoint monitoring, PowerShell automation, security auditing, and report generation.

Its goal is to simplify routine endpoint security checks and provide a foundation for more advanced security monitoring capabilities.

🔮 Future Improvements
Suspicious IP address extraction.
Brute-force login detection.
Severity-based alert scoring.
Windows Task Scheduler integration.
Advanced suspicious startup detection.
Email notifications for critical findings.
👨‍💻 Author

Mohamed Bennour

GitHub: @mohamedbennour31

⭐ If you find this project useful, consider giving it a star!
