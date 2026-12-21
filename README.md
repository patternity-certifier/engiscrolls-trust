# EngiScrolls trust snapshot

`v3-snapshot.json` is the current EngiScrolls 3.0 trust snapshot. Clients
fetch it from the URL pinned in `scripts/trust/v3-root.json` of
[Patternity/engiscrolls](https://github.com/Patternity/engiscrolls) and verify
it against the pinned root key. This repository only hosts the file; its
integrity comes from the signatures.

- `content.json` holds the issuer keys, the certification account and
  revocations. A change to issuer keys or the certification account needs a
  new delegation signed by the offline root.
- `delegation.json` is the root-signed delegation to the online snapshot key.
  It pins the authority fields above.
- The `Renew trust snapshot` workflow signs a new snapshot every day with the
  delegated key, valid for seven days, and publishes it only after
  verification against the pinned root. The root key is never used here.
