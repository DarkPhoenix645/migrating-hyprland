# Samba (SMB) & CUPS (Printer) Configuration Report

## Samba (SMB)

- Config directory: `/etc/samba/`
- Key file: `smb.conf` (workgroup, protocol, shares)
- Migration: Copy smb.conf, review /etc/samba/private/ manually for secrets

## CUPS (Printing)

- Config directory: `/etc/cups/`
- Key files: `cupsd.conf`, `printers.conf` (manual review needed)
- Migration: Copy cupsd.conf, review printers.conf for printer definitions
- Notes: No PPDs present, SSL directory protected
