#!/usr/bin/env bash
# Signs the next EngiScrolls trust snapshot with the delegated online key.
# The root-signed delegation pins issuer keys and the certification account,
# so this key can only refresh time and sequence and add revocations.
set -euo pipefail
: "${SNAPSHOT_FINGERPRINT:?}" "${RUNNER_TEMP:?}"
test -f delegation.json
sequence=1
if [ -f v3-snapshot.json ]; then
  sequence=$(( $(jq -r .message v3-snapshot.json | base64 -d | tail -n +2 | jq .sequence) + 1 ))
fi
now=$(date -u +%s)
stamp() { date -u -d "@$1" +%Y-%m-%dT%H:%M:%S.000Z; }
jq --argjson sequence "$sequence" --arg generated "$(stamp "$now")" --arg expires "$(stamp $((now + 604800)))" \
  '. + {sequence: $sequence, generatedAt: $generated, expiresAt: $expires}' content.json > "$RUNNER_TEMP/snapshot.json"
(cd engiscrolls && npx tsx scripts/v3/cli.ts sign-trust "$RUNNER_TEMP/snapshot.json" "$SNAPSHOT_FINGERPRINT" ../delegation.json) > "$RUNNER_TEMP/v3-snapshot.json"
# Publish only a snapshot that the pinned production root accepts.
(cd engiscrolls && EXPECTED="$sequence" SNAPSHOT="$RUNNER_TEMP/v3-snapshot.json" npx tsx -e "
(async () => {
  const { readFile } = await import('node:fs/promises');
  const { verifyTrust } = await import('./scripts/v3/trust.ts');
  const root = JSON.parse(await readFile('scripts/trust/v3-root.json', 'utf8'));
  const { snapshot } = await verifyTrust(await readFile(process.env.SNAPSHOT, 'utf8'), root);
  if (snapshot.sequence !== Number(process.env.EXPECTED)) throw new Error('Unexpected snapshot sequence');
})().catch(error => { console.error(error.message); process.exit(1); });")
mv "$RUNNER_TEMP/v3-snapshot.json" v3-snapshot.json
echo "Signed trust snapshot $sequence"
