# Security policy

## Supported versions

| Version | Supported |
| --- | --- |
| Latest release | :white_check_mark: |
| Older releases | :x: |

Fixes go into the next release rather than being backported.
Update a helper VM with `sudo svm-vmhelper update`.

## Reporting a vulnerability

Report privately through GitHub, not in a public issue:

1. Open the [Security tab](https://github.com/acebmxer/svm-vmhelper/security) of
   this repository.
2. Choose **Report a vulnerability**.
3. Describe the issue, how to reproduce it, and what an attacker gains.

Expect an acknowledgement within a few days. Please give a reasonable window
for a fix before disclosing publicly.

## Scope

In scope: the helper itself, its setup, its service, the update and signing scripts, and anything that lets someone without root on the helper VM read the pool password or a token, run code, or get an unsigned or older release installed.

Out of scope: what a pool administrator can already do to the pool. Also out of scope: problems in Simple VM Manager, XCP-ng, XenServer, Claude Code or the Python packages
itself (report those to its project), and anything requiring an attacker to
already have root on the host.
