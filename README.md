# @replay-db/replaydb-api

TypeScript-gRPC-Client für [replaydb](https://github.com/replay-db/replaydb) —
generiert mit [ts-proto](https://github.com/stephenh/ts-proto) aus
[`proto/replaydb.proto`](proto/replaydb.proto) für [`@grpc/grpc-js`](https://github.com/grpc/grpc-node).

## Installation

```sh
npm install @replay-db/replaydb-api
```

## Verwendung

```ts
import { credentials } from "@grpc/grpc-js";
import { ReplayDBClient, ExpectedVersionKind } from "@replay-db/replaydb-api";

const client = new ReplayDBClient("localhost:50051", credentials.createInsecure());

// Events an einen Stream anfügen
client.append(
  {
    appends: [
      {
        stream: "user-123",
        expectedKind: ExpectedVersionKind.ANY,
        events: [
          {
            eventId: crypto.randomUUID().replace(/-/g, ""),
            eventType: "user.registered.v1",
            payload: new TextEncoder().encode(JSON.stringify({ name: "Ada" })),
          },
        ],
      },
    ],
  },
  (err, res) => {
    if (err) throw err;
    console.log("committet bis global_seq", res.lastGlobalSeq);
  },
);

// Stream lesen (server-streaming)
const call = client.readStream({ stream: "user-123", fromVersion: 0, max: 100 });
call.on("data", (page) => {
  for (const ev of page.events) console.log(ev.streamVersion, ev.eventType);
});
call.on("end", () => console.log("fertig"));
```

## Umfang

Das Paket exportiert den `ReplayDBClient` sowie alle Message-Typen der
replaydb-gRPC-API: Event-Store (Append/ReadStream/ReadAll), das
bidirektionale Subscribe-Protokoll, Named Subscriptions mit Checkpoints,
WASM-Projektionen, Read-Model-Query (GetModel/ScanModels/IndexQuery),
Snapshots und Admin (ServerStats, Backup/Restore, ListStreams).

## Regenerieren

Die Stubs werden beim Release des Hauptrepos automatisch neu generiert, wenn
sich `replaydb.proto` geändert hat (Workflow `SDK-Sync` im
[Hauptrepo](https://github.com/replay-db/replaydb)). Die Generator-Logik liegt
zentral im Hauptrepo (`scripts/generate-sdks.sh`), nicht in diesem Repo.
Manuell aus einem Hauptrepo-Checkout:

```sh
bash scripts/generate-sdks.sh generate typescript <pfad-zu-diesem-checkout>
npm run build
```

## Versionierung

Dieses Paket folgt der API-Version des Servers (0.1.0).
