# EngiScrolls trust

Signed trust for [EngiScrolls 3.1](https://github.com/Patternity/engiscrolls/blob/main/docs/v31/ARCHITECTURE.md).

| File | Content |
| --- | --- |
| `v31-snapshot.json` | Trust Snapshot 2, valid for 7 days. It lists the issuer keys and the revocations, suspensions and rejections in force. |
| `v31-content.json` | The unsigned content that the next snapshot will carry. |
| `v31-delegation.json` | The offline root's delegation of the snapshot key, pinning the set of issuer keys. |

Workflows:
- **Renew trust snapshot 2** re-signs the snapshot daily.
- **Moderate** applies one reject, revoke, suspend or unsuspend action, dispatched by a listed moderator, and publishes the next snapshot at once.

The root key never enters CI. Appeals of moderation decisions are public issues in this repository.
