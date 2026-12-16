# Device configs

Exported running configs for R1, R2, ISP, SW1 and SW2, with secrets removed.

## Exporting a config from Packet Tracer

1. Open the device, go to the CLI tab and enter `terminal length 0`, then `show running-config`.
2. Copy the output into a text file named after the device, for example `configs/R1.txt`.

## Redacting before you commit

Even lab passwords shouldn't go on GitHub. Type 7 passwords (what `service password-encryption` produces) can be reversed in seconds, so they count as plain text. Run this from the repository folder:

```
chmod +x scripts/redact-configs.sh
./scripts/redact-configs.sh
```

It replaces secrets, passwords and OSPF keys with `<redacted>`, then lists any remaining lines that mention a secret, password or key so you can check them by eye.

Things the script leaves alone because they are fine to publish: usernames, the domain name, the SSH key size and the line saying MD5 authentication is on.
