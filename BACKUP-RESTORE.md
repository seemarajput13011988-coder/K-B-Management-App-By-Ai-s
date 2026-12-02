# K&B Management Nexus — Known-good backup

## Backup identity
- Backup branch: `backup/known-good-ota-1.0.576`
- Source release: `nexus-ota-1.0.576`
- Repository: `seemarajput13011988-coder/K-B-Management-App-By-Ai-s`
- App ID: `kandbnet.service2010`
- Production source branch at time of backup: `main`

## What this preserves
This branch was created from the published `nexus-ota-1.0.576` release ref. It preserves the source snapshot associated with that known-good OTA, including the invoice layout adjustment and the production UI assets verified by the OTA release workflow.

The published OTA release also contains the installable `nexus-update.zip` asset and `ota-manifest.json`.

## Rollback instruction
If the owner asks to **rollback K&B Management Nexus to the saved backup**, first inspect this branch and compare it with the current production branch. Restore the required app source from `backup/known-good-ota-1.0.576` (or create a rollback branch from it), then run the production build and OTA validation workflow. Publish a new, higher OTA version from the restored code. Do not try to move the live app version backwards to 1.0.576, do not overwrite unrelated later fixes without checking the diff, and do not claim the phone is restored until the OTA is installed and verified on-device.

## Validation record
- OTA release: https://github.com/seemarajput13011988-coder/K-B-Management-App-By-Ai-s/releases/tag/nexus-ota-1.0.576
- Successful workflow run: https://github.com/seemarajput13011988-coder/K-B-Management-App-By-Ai-s/actions/runs/46893748964
- OTA SHA-256: `ea83d3176e381b67bf6f0ef6ef4e2eedfd29d83191c664e127dc8fce91721301`

This is a source-code rollback point and release archive, not a backup of live customer/staff database records or secrets.
