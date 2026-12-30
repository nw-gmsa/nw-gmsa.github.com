<div class="alert alert-warning" role="alert">
Draft. Built on the development Regional Integration Engines (RIEs) between the North West and North East and Yorkshire, December 2026. Not yet agreed with NE&amp;Y Genomics or NHS England. The design is in the use cases' <a href="https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/TestDirectory-AnnexA-EndpointGossip.md">Test Directory, Annex A: Sharing Endpoints between RIEs without a central registry (gossip)</a>.
</div>

Each Regional Integration Engine (RIE) knows the `Endpoint`s it routes to: its Trusts, laboratories, regional records, and its bridges to other networks. The RIEs run on separate servers, run by separate organisations, and there is no central Endpoint registry. Instead each RIE:

- is the **only author** of its own network's Endpoints, which it publishes as an **Endpoint set** with a version;
- **gossips by pull**: on a timer, it reads which sets each peer holds and reads any that is newer than its own copy. A peer serves every set it holds, not only its own, so every RIE soon holds every network's set, even one it has no direct connection to.

Nothing is ever written into another RIE: a peer only answers reads. That is also what makes it acceptable to a national service such as NHS England, which only has to answer a search.

This is the [Gossip pattern](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/09-DirectoryServicesAndRouting.html#14-gossip-every-engine-learns-every-route) of the [Health Interoperability Handbook](handbook.html): in the [Diagnostic 'Rail' Network](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/01-DiagnosticRailNetwork.html#a-new-station-or-a-train-that-no-longer-stops), each company prints numbered notices of its own timetable changes, a new station served or a train that no longer stops, and every company passes on every notice it holds, so all of them hear of a change with no central office.

### Actors

| Actor | Role |
|---|---|
| **Origin RIE** | The one RIE that makes a network's Endpoint set, and signs it |
| **Peer** | Another RIE, reached over the bridge that already carries orders and reports, which serves `$gossip` |
| **Directory** | A FHIR server that answers an IHE mCSD `Endpoint` search (e.g. NHS England's), for a network with no RIE |

### Transactions

```mermaid
sequenceDiagram
    participant NEY as NE&Y RIE<br/>(699N0)
    participant NW as North West RIE<br/>(699X0)
    participant DIR as NHS England<br/>directory

    NW ->> DIR: GET Endpoint?organization:identifier=... (ITI-90)
    DIR -->> NW: searchset of London North's Endpoints
    Note over NW: Makes and signs 69A70's set
    NEY ->> NW: GET $gossip
    NW -->> NEY: digest: 699X0 v42, 699N0 v17, 69A70 v5
    Note over NEY: 699X0 and 69A70 newer than its copies
    NEY ->> NW: GET $gossip?network=699X0
    NW -->> NEY: Binary: 699X0's signed set
    NEY ->> NW: GET $gossip?network=69A70
    NW -->> NEY: Binary: 69A70's signed set
    Note over NEY: Checks each signature and stores it
```

#### Read the digest: `GET [base]/$gossip`

The system operation [$gossip](OperationDefinition-gossip.html), with no parameter, returns a `Parameters` resource with one `set` for each network whose Endpoint set the RIE holds: its `network` (ODS code), `version`, `lastUpdated` and `confirmed` (the heartbeat). See the [example](Parameters-gossip-digest.html).

```
GET https://rie.example.nhs.uk/fhir/ney/$gossip
Accept: application/fhir+json
Cache-Control: no-cache, no-store
```

#### Read one network's set: `GET [base]/$gossip?network={ODS}`

Returns the set itself, as a `Binary` with `contentType` `application/fhir+json; fhirVersion=5.0`, whose `data` is the set exactly as its maker made and signed it. A reader fetches a set only when the digest's version is higher than the one it holds; for the same version it keeps the digest's newer `confirmed`, without reading the set again.

```json
{
  "resourceType": "Binary",
  "id": "699N0",
  "meta": { "versionId": "1798023751", "lastUpdated": "2026-12-23T11:02:31Z" },
  "contentType": "application/fhir+json; fhirVersion=5.0",
  "data": "eyJyZXNvdXJjZVR5cGUiOiJCdW5kbGUiLCJpZCI6IjY5OU4wIiwi..."
}
```

#### Search the Endpoints: `GET [base]/Endpoint?...` (IHE mCSD ITI-90)

An RIE also answers [IHE mCSD Find Matching Care Services [ITI-90]](https://profiles.ihe.net/ITI/mCSD/ITI-90.html) for `Endpoint`, from every set it holds, as FHIR R4: R5's extra `connectionType` codings and `description` become the R5 cross-version extensions, each payload's types go into `payloadType`, `meta.source` is the network whose set it is and `meta.lastUpdated` when that set was made. `GET [base]/Endpoint/{id}` reads one.

| Parameter | Type | |
|---|---|---|
| `_id`, `identifier`, `status` | token | |
| `name` | string | starts with, case ignored |
| `organization` | reference | the managing organisation; with `:identifier`, by its ODS code (`https://fhir.nhs.uk/Id/ods-organization-code\|RR8`) |
| `connection-type`, `payload-type` | token | |
| `_lastUpdated` | date | when the Endpoint's set was made |
| `network` | token | [the network whose set it is in](SearchParameter-Endpoint-network.html) |

Any other parameter or modifier is refused (`400`) rather than ignored, so a search never quietly returns every Endpoint.

```
GET https://rie.example.nhs.uk/fhir/ney/Endpoint?organization:identifier=https://fhir.nhs.uk/Id/ods-organization-code|RR8
```

### The Endpoint set

A network's Endpoint set is a FHIR **R5** `Bundle`, type `collection`, of the `Endpoint` resources the network maintains. R5, because that is the version the networks' Endpoints are maintained in (R5's `Endpoint` has repeating `connectionType` and `payload`).

| Element | |
|---|---|
| `id`, `identifier` | the network's ODS code (`https://fhir.nhs.uk/Id/ods-organization-code`) |
| `meta.versionId` | the set's **version**: the time in seconds when it changed, or one more than the last, so it only goes up |
| `meta.lastUpdated`, `timestamp` | when this version was made |
| `meta.tag` | [`network-endpoint-set`](CodeSystem-network-endpoint-set.html) `endpoint-set` |
| `meta.extension` | how it was made: [by its RIE's production](StructureDefinition-network-endpoint-set-production.html), [uploaded](StructureDefinition-network-endpoint-set-upload.html), or [read from a directory](StructureDefinition-network-endpoint-set-directory.html) |
| `entry.resource` | `Endpoint`s, each with its production item's state ([`endpoint-production-item`](StructureDefinition-endpoint-production-item.html)) and the delivery items that send to it ([`endpoint-configured-by`](StructureDefinition-endpoint-configured-by.html)); an Endpoint calculated from the production's configuration is tagged [`endpoint-source`](CodeSystem-endpoint-source.html) `production` |
| `signature` | the maker's signature (below) |

A newer version **replaces the whole set**: an Endpoint that has gone is simply missing, so no deletions are needed. Only the origin makes its set, so two versions never conflict. Which set replaces which, whatever their versions: one from the network's own RIE, over one read from a directory, over an uploaded one.

### Signing

Each set is signed by the RIE that made it, so a peer can pass a set on but can't change it. The signature is FHIR's own, `Bundle.signature`:

| Element | Value |
|---|---|
| `type` | `urn:iso-astm:E1762-95:2013#1.2.840.10065.1.12.1.14` Source Signature |
| `when` | when the set was made |
| `who` | the signer, by ODS code (`identifier`) |
| `sigFormat` | `application/jose` |
| `data` | a **detached JWS** ([RFC 7515](https://www.rfc-editor.org/rfc/rfc7515) appendix F), `RS256`, with the signer's certificate in `x5c` |

The JWS is over the set **without its `signature`**, in JSON canonical form ([RFC 8785](https://www.rfc-editor.org/rfc/rfc8785): no white space, members sorted by name), as UTF-8. However many times the set is parsed, stored and served again, its canonical form is the same, so the signature still holds. It covers the version too, so no one passing a set on can raise its version to block a newer one.

A reader stores a set only if:

- the certificate was issued by a CA it trusts;
- the certificate's subject CN is the network that should have signed: the origin, or for a set made for a network with no RIE the RIE that made it (the `rie` of its upload or directory extension), and `who` names it too;
- the signature matches the set;
- the version is newer than the one held, and the set is a network in the directory, all `Endpoint`s, none managed by an organisation the directory gives to another network.

The heartbeat (`confirmed` in the digest) isn't signed: a peer could make a quiet RIE look alive, but it can't change its Endpoints.

### A network with no RIE

London North Thames (`69A70`) has no RIE: its orders and reports go through NHS England's Genomic Order Management Service (GOMS). The RIEs think Great Ormond Street Hospital (GOSH, `RP4`) is one of its organisations, but only from their own hand-written copy of its details. Read from NHS England, from its directory (Care Directory Services) as an mCSD search, or from GOMS serving `$gossip`, every RIE knows for certain, and learns when it changes. One RIE reads its Endpoints from NHS England's directory each round with an mCSD search by the network's organisations (`organization:identifier`, following `next` links), makes its set, signs it and gossip passes it on. It makes a new version only when the Endpoints change; otherwise it only confirms the set, so a reader can tell when the directory was last read. Where no directory can be read, a person uploads the set once on any RIE instead.

### Security

- `$gossip` and the `Endpoint` search are answered only for the bridges from other RIEs, over the connections that already carry orders and reports (TLS, with the bridge's authentication), and refused for anyone else (`403`).
- They are read only (`GET`): `$gossip` has no side effects, and nothing reaches the FHIR repository.
- An Endpoint set holds organisation data only: addresses, message types, item state. No patient data.

### Artefacts

- [OperationDefinition gossip](OperationDefinition-gossip.html)
- [SearchParameter Endpoint network](SearchParameter-Endpoint-network.html)
- CodeSystems: [network-endpoint-set](CodeSystem-network-endpoint-set.html), [endpoint-source](CodeSystem-endpoint-source.html)
- Extensions: [network-endpoint-set-production](StructureDefinition-network-endpoint-set-production.html), [network-endpoint-set-upload](StructureDefinition-network-endpoint-set-upload.html), [network-endpoint-set-directory](StructureDefinition-network-endpoint-set-directory.html), [endpoint-production-item](StructureDefinition-endpoint-production-item.html), [endpoint-configured-by](StructureDefinition-endpoint-configured-by.html)
- Example: [the digest](Parameters-gossip-digest.html)
