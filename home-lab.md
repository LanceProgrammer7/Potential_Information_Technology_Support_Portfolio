# Home Lab Documentation

## Overview

This repository documents a small virtual home lab used to practice system administration and networking fundamentals. The environment provides a safe place to configure systems, manage users and permissions, share files, and test basic backup and recovery workflows.

## Lab objectives

- Build and manage virtual machines running Windows and/or Linux.
- Practice user and group administration.
- Configure shared folders and access permissions.
- Set up and test basic network connectivity.
- Perform backup and recovery exercises.
- Record configuration changes, troubleshooting steps, and lessons learned.

## Environment

- Virtualization platform: [VirtualBox / VMware / Hyper-V / other]
- Guest operating systems: [Windows version], [Linux distribution and version]
- Network mode: [NAT / bridged / host-only / other]
- Host operating system: [Host OS and version]
- Lab purpose: Personal learning and portfolio documentation

Replace bracketed values with the configuration used in your lab. Avoid including passwords, license keys, public IP addresses, or other sensitive information.

## Lab topology

Add a diagram or description of how the virtual machines connect. For example:

```text
Host computer
└── Virtual network: [network name and mode]
    ├── [Windows VM name] — [purpose]
    └── [Linux VM name] — [purpose]
```

Document each machine’s role, operating system, and relevant network settings. Use private or host-only networking when you want the lab isolated from your regular network.

## Tasks and exercises

### Virtual machines and operating systems

- Created virtual machines for `[operating systems]`.
- Configured virtual hardware such as CPU, memory, storage, and network adapters.
- Installed guest operating systems and applied available updates.
- Recorded VM names, roles, and configuration changes.

### User and group management

- Created test user accounts and groups.
- Assigned users to groups based on the access required for each exercise.
- Tested account access and documented the results.
- Removed or disabled test accounts when they were no longer needed.

### Shared folders and permissions

- Configured `[Windows shares / Linux shares / hypervisor shared folders]`.
- Tested access using different user accounts and group memberships.
- Verified that permitted users could access the intended files and that unauthorized test accounts could not.
- Documented the permissions applied and any troubleshooting steps.

### Basic networking

- Configured each VM’s network adapter and documented its network mode.
- Checked network settings such as IP address, subnet mask, gateway, and DNS configuration where applicable.
- Tested connectivity between lab systems and the host as appropriate.
- Recorded the commands or tools used, such as `ipconfig`, `ip`, and `ping`.

### Backup and recovery

- Created a backup or snapshot before selected configuration changes.
- Practiced restoring a file, VM snapshot, or other lab data.
- Checked that the restored system or data was usable.
- Documented what was backed up, how recovery was performed, and any limitations.

Use snapshots as a learning aid, not as a substitute for independent backups of important data.

## Example Exercise Log

### [YYYY-MM-DD] — [Exercise name]

- Result: [Successful / needs follow-up]
- Notes: [What you learned, changed, or would investigate next]

## Troubleshooting notes

For each issue, record:

1. Symptom: What was not working?
2. Checks performed: What settings, logs, or commands did you review?
3. Resolution: What change resolved the issue, if known?
4. Follow-up: What would you test or document next time?

Do not include credentials or sensitive machine-specific information in troubleshooting notes.

## Skills practiced

- Virtual machine setup and configuration
- Windows and/or Linux administration
- User and group management
- File sharing and permission testing
- Basic IP networking and connectivity checks
- Backup, snapshot, and recovery workflows
- Technical documentation and troubleshooting

## Scope and safety

This is a personal practice environment for learning and demonstration. Use test accounts and non-sensitive sample data. Keep configurations and screenshots free of credentials, personal information, and other secrets.
