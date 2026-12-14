# Security policy

## Reporting a vulnerability

Please report security problems privately through GitHub: open the repository's **Security** tab and choose **Report a vulnerability** (private vulnerability reporting). Please do not open a public issue for something exploitable.

## What counts

This repo ships prompt content and installers that run on a developer's machine, so the interesting problems are:

- an installer or hook script that deletes, overwrites or executes something it should not;
- a skill, hook or manifest that leaks personal data, credentials or paths from the user's machine;
- a skill whose text can be steered into an unsafe action by untrusted input it is designed to read (listings, PDFs, web pages, carry-forward files);
- a third-party skill or plugin pinned here (`apm.lock.yaml`, `plugins.list`) that has changed to something harmful.

## Third-party content

Third-party skills are pinned by commit and content hash, but they are prompt text that loads into agent sessions, and whole plugins in `plugins.list` install at their marketplace's current version with no pin. Read the diff of any update before accepting it (see `README.md`).

## Supported versions

Only the latest release (`VERSION` on `main`) is supported.
