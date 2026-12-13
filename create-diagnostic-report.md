# Create a Windows Diagnostic Report

## Purpose

Document how to use the PowerShell Support Scripts toolkit to create a basic diagnostic report. The report collects system, disk-space, network-connectivity, and running-service information to help with routine troubleshooting.

## Scope

This procedure applies to Windows computers where the user is authorized to run the repository’s `support-scripts.ps1` script.

The report includes device and operating-system details, disk capacity and free space, a basic connectivity test, and a list of running services. It does not diagnose every issue or replace organization-specific support procedures.

## Required access or equipment

- A Windows computer with PowerShell 5.1 or later.
- A local copy of this repository containing `support-scripts.ps1`.
- Permission to run the script under the organization’s policies.
- A network connection for the connectivity test.
- Access to the folder where the script is stored.

Administrator access is not normally required for the report. Do not change execution policy or bypass organizational controls to run the script.

## Step-by-step instructions

1. Save any open work.
2. Open PowerShell.
3. Change to the folder containing `support-scripts.ps1`. For example:

   ```powershell
   Set-Location "C:\Path\To\Repository"
