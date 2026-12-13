<div class="alert alert-info" role="alert">
This page is published from
<a href="https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/Diagnostics%20Interoperability%20Handbook/07-RegionalIntegrationEngine.md">Chapter 7: The Regional Integration Engine</a>
of the Diagnostics Interoperability Handbook, which also gives the business case. Edit the handbook, not this page.
</div>

Diagnostic Integration Patterns are the patterns the NW Genomics Regional Integration Engine (RIE) is
built from. Most are [Enterprise Integration Patterns](https://www.enterpriseintegrationpatterns.com/),
applied to diagnostic orders and reports; each is shown with the NW Genomics systems that use it. The
use cases that follow show how they combine for NHS England integration.

### How it works: eleven proven patterns

The RIE is built from established
[Enterprise Integration Patterns](https://www.enterpriseintegrationpatterns.com/), the common
language integration architects use worldwide. The diagrams follow the same notation. Grey boxes
are systems, pipes are message channels, yellow boxes are patterns, and the small token on each
pipe shows the message format. All but two are Enterprise Integration Patterns. Pattern 7, System
of Systems, comes from systems engineering and describes how systems are built from other systems.
Pattern 9, REST API, is the FHIR RESTful API, the main way FHIR is used for integration.

#### 1. Message Translator: any format in, the regional standard out

The [Message Translator](https://www.enterpriseintegrationpatterns.com/patterns/messaging/MessageTranslator.html)
converts each system's format into the regional standard, and back again.

![Message Translator](rie-translator.svg)

| From | To | Example |
|---|---|---|
| HL7 v2 | FHIR Message | Primary or Secondary LIMS reports (`ORU_R01`) delivered to Trusts as FHIR |
| FHIR Message | HL7 v2 | Trust or GOMS orders delivered to a LIMS that only accepts HL7 v2 |
| CSV | FHIR Message | Digital Whole Genome Sequencing (dWGS) manifests from a partner GLH |
| ASTM | FHIR Message | Cepheid GeneXpert analyser results (for example BCR-ABL1 monitoring) |
{:.grid}

Each laboratory system needs only one translator, written by the people who know that system
best.

> **Railway analogy:** [Diagnostic 'Rail' Network: Steam, diesel and electric](DiagnosticRailNetwork.html#steam-diesel-and-electric)

#### 2. Dynamic Router: one inbound channel, many destinations

The [Dynamic Router](https://www.enterpriseintegrationpatterns.com/patterns/messaging/DynamicRouter.html)
decides where each order or report goes. It uses rules such as the recipient organisation, the
test and the report type.

![Dynamic Router](rie-router.svg)

A FHIR or HL7 v2 message can be routed to the right LIMS (for example the Primary LIMS for variant testing,
or a Secondary LIMS for pharmacogenomics), or to the right NHS Trust TIE or EPR. Adding a new Trust or
laboratory means adding a routing rule. Existing interfaces do not change.

> **Railway analogy:** [Diagnostic 'Rail' Network: Which station takes which train](DiagnosticRailNetwork.html#which-station-takes-which-train)

#### 3. Messaging Gateway: one way to reach every external API

The [Messaging Gateway](https://www.enterpriseintegrationpatterns.com/patterns/messaging/MessagingGateway.html)
hides the details of each external system's API. Inside the RIE, everything is a FHIR Message.
The gateway does the rest.

![Messaging Gateway](rie-gateway.svg)

- **NHS England GOMS**: FHIR RESTful transactions and `Task` polling, secured with OAuth2. This is
  how the RIE will connect to the Genomic Order Management Service.
- **FHIR repositories**: FHIR RESTful, for example the optional regional FHIR repository.
- **IHE XDS**: XML SOAP (ITI-41), or the FHIR based IHE MHD equivalent (ITI-105), for shared care
  records.

Because the gateway is separate, the RIE can switch a partner from direct FHIR Messaging to GOMS
by changing a setting. The rest of the RIE does not change.

#### 4. Message enrichment: narrative and structured results in one report

The [Content Enricher](https://www.enterpriseintegrationpatterns.com/patterns/messaging/DataEnricher.html)
adds data the sender didn't include, looked up from somewhere else. In the RIE, that somewhere
else is the FHIR Repository, and the data is structured results stored earlier on the same
order. Because the result arrives separately and is joined to the report later, this is also an
[Aggregator](https://www.enterpriseintegrationpatterns.com/patterns/messaging/Aggregator.html):
two messages about the same order become one report.

![Content Enricher](rie-enricher.svg)

**Every message that passes a switch leaves a copy in the yard.** The RIE appears on the network
twice, as the Order Switch and the Results Switch (see the
[network map](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/TestDirectory.md#network-map)). Each switch's
[Message Dispatcher](#6-message-dispatcher-one-message-many-systems) writes a copy of every message passing
it into the FHIR Repository: orders, sub-orders and work orders from the
Order Switch, and reports and results from the Results Switch. The FHIR Repository is the rail
yard beside the line. Wagons from earlier trains wait in its sidings.

**The patient's genomic record is assembled during the pathway.** No single message carries the whole
test request, so the repository builds it up as each message passes, correlated on the patient,
order and specimen identifiers (the aggregate of
[Chapter 2](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/Diagnostics%20Interoperability%20Handbook/02-OrderingProcess.md#assembling-the-aggregate-from-many-messages)). Enrichment reads
from that assembled genomic record: by the time the report arrives, the order, sub-orders, work orders,
specimens and structured results for the same request are already there. See
[Chapter 15: The Rail Yard](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/Diagnostics%20Interoperability%20Handbook/15-GenomicClinicalRepository.md) for the repository itself.

**When a report passes the Results Switch, the RIE picks up wagons from the yard.** It looks in
the FHIR Repository for structured results that belong to the same order, matching on the
patient, order (placer and filler order numbers) and specimen identifiers, and couples them to
the report before it is routed on. Two examples:

| Report from the Primary LIMS | Wagons picked up from the yard | Enriched report |
|---|---|---|
| MRD (BCR-ABL1) monitoring report, narrative and PDF | Cepheid GeneXpert result (BCR-ABL1 ratio), stored when the analyser result passed the Results Switch | MRD report with the PDF and the structured Cepheid result |
| Genomic report, narrative and PDF | Reportable Variants from Omics DSS, stored when Omics DSS returned its results | Genomic Report with the PDF and structured variants |
{:.grid}

```mermaid
graph LR

    subgraph Analysis[Earlier on the same order]
        Cepheid["Cepheid GeneXpert<br/>(ASTM)"]
        OmicsDSS["Omics DSS<br/>(FHIR)"]
    end

    PrimaryLIMS["Primary LIMS<br/>(report authorised by a<br/>Genomic Clinical Scientist)"]

    subgraph RIE[RIE]
        ResultsSwitch["Results Switch"]
        Enricher["Message enrichment<br/>match on patient,<br/>order and specimen ids"]
    end

    FHIRRepository[("FHIR Repository<br/>(rail yard)")]

    Recipient["Order Placer, Single Patient<br/>Record (UGR), shared care record"]

    Cepheid --> |"BCR-ABL1 result"| ResultsSwitch
    OmicsDSS --> |"Reportable Variants"| ResultsSwitch
    ResultsSwitch -.-> |"copy of every result"| FHIRRepository
    ResultsSwitch --> |"CSV for import"| PrimaryLIMS

    PrimaryLIMS --> |"Report: narrative + PDF<br/>(ORU_R01)"| ResultsSwitch
    ResultsSwitch --> Enricher
    FHIRRepository --> |"stored results<br/>for the same order"| Enricher
    Enricher --> |"Enriched report<br/>PDF + structured results<br/>(HL7 v2 or FHIR)"| Recipient

    classDef yard fill:#FFE6CC;
    class FHIRRepository yard
```

*Results from Cepheid and Omics DSS pass the Results Switch first and a copy is kept in the FHIR
Repository. When the Primary LIMS's authorised report passes the same switch, the RIE adds those stored
results to it.*

```mermaid
sequenceDiagram

participant Analyser as Cepheid / Omics DSS
participant RS as Results Switch (RIE)
participant Repo as FHIR Repository
participant PrimaryLIMS as Primary LIMS
participant Recipient as Order Placer / Single Patient Record (UGR)

Analyser ->> RS: Structured result (BCR-ABL1 ratio, Reportable Variants)
RS ->> Repo: Store copy (Observation)
RS ->> PrimaryLIMS: Result as CSV for import
PrimaryLIMS ->> PrimaryLIMS: Report written, clinical assurance,<br/>authorised by Genomic Clinical Scientist
PrimaryLIMS ->> RS: Report (ORU_R01: narrative + PDF)
RS ->> Repo: Store copy (DiagnosticReport)
RS ->> Repo: Search results for the same patient, order and specimen
Repo -->> RS: Observations
RS ->> RS: Add Observations to the report
RS ->> Recipient: Enriched report (PDF + structured results)
```

**The report is attested; the enrichment must not change that.** Reports from the Primary LIMS go through
clinical assurance and are authorised by a Genomic Clinical Scientist before they are sent, so the
report, and its PDF, is the attested record. Enrichment only adds structured copies of results the
report was written from. It doesn't change the narrative, the conclusion or the PDF, and it doesn't
add results that weren't part of the reviewed report. This keeps the rules simple:

- **The PDF (or narrative) stays the attested report.** The structured results are carried
  alongside it, linked to the same `DiagnosticReport` (`DiagnosticReport.result`), and the
  attester (`OBR-32`, `DiagnosticReport.resultsInterpreter`, `Composition.attester`) still
  refers to the whole report.
- **Only results for the same order are added**, matched on identifiers, never on patient alone.
  If no match is found, the report is sent as it arrived rather than held back.
- **Status follows the report.** A preliminary or amended report is enriched with the results it
  was written from, and a corrected result needs a corrected report, not a silent update.

The recipient gets one report with both the attested narrative and the structured results, in
HL7 v2 or FHIR. That is what the HTML + structured document train for shared care records and the
Single Patient Record (UGR) needs ([Chapter 8](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/Diagnostics%20Interoperability%20Handbook/08-SharedCareRecordsAndSPR.md#marshalling-the-document-train)). Most LIMS
cannot produce this kind of report on their own, and none of them have to: the analyser and the
LIMS each send what they already have.

**The same pattern can enrich an order.** The data doesn't have to come from the RIE's own FHIR
Repository. For a reflex order from pathology to genomics, the pathology laboratory sends an
`OML_O21` with only a reference to its report, and the RIE looks the report up from a **data
repository** (the laboratory's EU Health Data API, for example Epic or Magentus FHIR) or a
**document repository** (the EU Health Document API: GMCR, or the regional IHE XDS / MHD
systems). It adds the report to the order as prior results before passing it on: to the
genomics LIMS as HL7 v2, or to NHS England GOMS as a FHIR `ServiceRequest` and `Task` when the
order goes to another Genomic Laboratory Hub. The same rules apply: match on identifiers, and if nothing is found, pass the
order on as it arrived. See [Pathology to Genomics Reflex, option
2](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/PathologyToGenomicsReflex.md#option-2-messaging-with-the-pathology-report-looked-up-enrichment).

![Content Enricher: order enriched with the pathology report](rie-enricher-order.svg)

For a less technical version, see
[Chapter 15: The Rail Yard](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/Diagnostics%20Interoperability%20Handbook/15-GenomicClinicalRepository.md#picking-up-wagons-message-enrichment).

> **Railway analogy:** [Diagnostic 'Rail' Network: Depots and yards: where the UGR fits](DiagnosticRailNetwork.html#depots-and-yards-where-the-ugr-fits)

#### 5. Canonical Data Model: the reason the other patterns stay simple

The [Canonical Data Model](https://www.enterpriseintegrationpatterns.com/patterns/messaging/CanonicalDataModel.html)
is one shared data model that every system translates to and from. It does not belong to any one
EPR or LIMS.

> **Note: this is not the FDP Canonical Data Model.** The canonical data model here is not the NHS
> England Federated Data Platform (FDP) Canonical Data Model. It is an NHS superset of that model for
> diagnostics. See [NHS FDP Canonical Data Model](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/FDPCanonicalDataModel.md).

![Canonical Data Model](rie-canonical.svg)

The RIE's canonical model is the [NW Genomics FHIR Implementation Guide](https://nw-gmsa.github.io/).
It defines each requirement once, as a FHIR profile, and applies it to HL7 v2, FHIR and IHE XDS.
It conforms to:

- HL7 Europe Laboratory Report (the EU laboratory report standard, and the route to European
  Health Data Space conformance)
- HL7 FHIR Genomics Reporting
- NHS England Genomics FHIR Implementation Guide and the Genomics Master Dataset
- NHS Data Dictionary
- HL7 UK Core

Local LIMS are converted to the canonical model by translators in the RIE. NHS Trust systems are
converted by their existing TIEs, which their own teams already maintain. With N laboratories and
M Trusts, this needs **N + M** translations rather than **N × M** point-to-point interfaces.

> **Railway analogy:** [Diagnostic 'Rail' Network: Steam, diesel and electric](DiagnosticRailNetwork.html#steam-diesel-and-electric)

#### 6. Message Dispatcher: one message, many systems

A [Message Dispatcher](https://www.enterpriseintegrationpatterns.com/patterns/messaging/MessageDispatcher.html)
consumes messages from one channel and hands each to the performer that processes it. It is the
simplest way to join separate systems, and every Trust integration engine (TIE) already works this way.

![Message Dispatcher](rie-dispatcher.svg)

For example, a TIE takes a laboratory report (`ORU_R01`) and files it in two systems: the EPR, which
records the structured result, and the electronic document management system (EDMS), which keeps the
report as a document. The EPR and the EDMS are each systems in their own right, from different
suppliers, and each works without the other. The TIE's dispatcher hands the report to an EPR performer
and an EDMS performer, so the report appears in both.

Strictly, a dispatcher gives each message to one performer. Because the same report goes to both, the
TIE pairs the dispatcher with a
[Recipient List](https://www.enterpriseintegrationpatterns.com/patterns/messaging/RecipientList.html).

Joined this way, the EPR, the EDMS and the TIE form a small
[system of systems](#7-system-of-systems-systems-built-from-systems). The RIE builds on the same idea.

The North West RIE uses the same pattern at regional scale. NHS Trusts send laboratory orders
(`OML_O21`) through their TIEs to one inbound channel on the RIE. The Order Message Dispatcher hands each
order to a FHIR performer, which files it in the FHIR Repository, and to a LIMS performer, which places it
in the laboratory LIMS.

![Message Dispatcher: the NW RIE filing a Trust order in the FHIR Repository and the LIMS](rie-dispatcher-nw.svg)

Reports flow back the same way. The laboratory LIMS sends each report (`ORU_R01`) to one inbound channel
on the RIE. The Report Message Dispatcher hands it to three performers: one returns it to the requesting
NHS Trust's TIE, which files it in the EPR and the EDMS; one files it in the FHIR Repository; and one
publishes it as a document to the regional shared care records.

![Message Dispatcher: the NW RIE filing a LIMS report with the Trust, the FHIR Repository and the shared care records](rie-dispatcher-nw-report.svg)

#### 7. System of Systems: systems built from systems

A [System of Systems](https://en.wikipedia.org/wiki/System_of_systems) is a set of systems that each
work on their own, often owned and run by different organisations, joined so that together they
deliver something none of them can deliver alone. Integration engines build systems this way.

![System of Systems: systems built from systems](rie-system-of-systems.svg)

The diagram joins the three
[Message Dispatcher](#6-message-dispatcher-one-message-many-systems) diagrams. It uses the same layout as the
[North West network map](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/TestDirectory.md#network-map): orders go out on the right and reports come back
on the left.

- **A Trust integration engine (TIE).** A TIE takes a laboratory report and files it in the EPR and in
  the electronic document management system (EDMS), each a system in its own right. Joined by the TIE's
  Message Dispatcher, they form a small system of systems: the NHS Trust.
- **The Order Switch.** The Trust's TIE sends each order (`OML_O21`) to the RIE's Order Message
  Dispatcher, which places it in the laboratory LIMS and files a copy in the FHIR Repository. A
  [Dynamic Router](#2-dynamic-router-one-inbound-channel-many-destinations) picks the LIMS that does the
  test (the Primary LIMS or a Secondary LIMS). On the network map this is the **Order Switch**.
- **The Results Switch.** The LIMS sends each report (`ORU_R01`) to the RIE's Report Message Dispatcher,
  which returns it to the Trust's TIE, files it in the FHIR Repository and publishes it to the shared care
  records. On the network map this is the **Results Switch**.

Each of these is a system of its own, and the Trust is a system of systems itself. The RIE, connecting
them through its two dispatchers, is a system of systems too: the
[North West Diagnostic Network](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/TestDirectory.md#network-map). The network map draws the whole
network this way, with more Order Placers, more laboratories and more shared care records.

The [Messaging Bridge](#8-messaging-bridge-joining-two-integration-engines) takes this a scale further,
joining one system of systems to another.

#### 8. Messaging Bridge: joining two integration engines

The Messaging Bridge is how one [system of systems](#7-system-of-systems-systems-built-from-systems) joins another. The link between two RIEs is a
[Messaging Bridge](https://www.enterpriseintegrationpatterns.com/patterns/messaging/MessagingBridge.html):
it connects two separate messaging systems, each with its own channels and routing, so that a
message on one carries on as a message on the other. Neither engine sees inside the other. Each
treats the other region as one more destination in its routing rules, and hands it the message in
the canonical model.

![Messaging Bridge: the NW and NE&Y RIEs](rie-bridge.svg)

Inside each region, the links to NHS Trusts and to the GLH LIMS are HL7 v2. Each RIE has a
[Message Translator](#1-message-translator-any-format-in-the-regional-standard-out) that converts
HL7 v2 to and from FHIR, so only the bridge itself carries FHIR. We chose FHIR for the bridge because
its data model is wider than HL7 v2's, leaving room to grow. At present, though, only data items
modelled in both HL7 v2 and FHIR are used, so a message converted from HL7 v2, sent over the bridge
and converted back loses nothing.

The first bridge joins the NW Genomics RIE and the NE&Y RIE at Leeds GLH (see the
[Trans-Pennine example](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/TestDirectory.md#trans-pennine-example-messaging-bridge)). Each engine has a channel
to the bridge and a channel from it, one for each direction:

- **What crosses it.** Orders and sub-orders (`LAB-1`, `LAB-35`) from either region for a laboratory
  in the other, the results and reports for them (`LAB-3`, `LAB-36`), order status updates, and Leeds
  GLH's decentralised whole genome sequencing (dWGS) manifests, converted to orders on the NE&Y side.
- **How.** FHIR Messages (`$process-message`) over a secure, authenticated HTTPS connection between
  the two sites. HL7 v2 over HTTPS is kept, enabled, as an
  alternative.
- **Routing.** Each engine's Dynamic Router knows which GLHs are reached over the bridge. An order or
  report for one of them goes over the bridge as the FHIR Message itself. An update on the other
  GLH's own order goes as an order status update (`O51`), not as a new order.
- **Arrival.** On the far side the message enters the other engine like any message from its own
  region: it is stored, routed and delivered by that engine's own rules. A report addressed to "the
  EPR" at the other GLH is sent to the NHS Trust named in the report (its hospital spell `PV1-19`,
  parent order `ORC-8` or location `PV1-3`).

The bridge doesn't translate formats or change the payload; translation happens at the edges, in each
region's own Translator, and the canonical model is the same on both sides. That is what keeps it small: two outbound connections, two inbound services and a few routing
rules, rather than an interface for every Trust and laboratory in the other region.

##### A bigger system: the network of RIEs

Joined by a bridge, the North West and North East and Yorkshire systems of systems form a bigger
system: a [network spanning the North](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/TestDirectory.md#trans-pennine-example-messaging-bridge). As more
regions add an RIE and a bridge, it grows again.

The systems need not all be RIEs. NHS England GOMS is a national system with its own workflow (FHIR
RESTful `Task`s), used by North Thames GLH and the NHS Trusts that order through it. Each RIE joins
it in the same way as it joins another RIE: through a bridge, here the RIE's
[Messaging Gateway](#3-messaging-gateway-one-way-to-reach-every-external-api) to GOMS. To the routing
rules, GOMS is one more system that can be reached over a bridge.

The usual characteristics of a System of Systems (Maier) apply to the network of RIEs:

| Characteristic | In the network of RIEs |
|---|---|
| Operational independence | Each RIE delivers orders and reports in its own region, whether or not a bridge is up. |
| Managerial independence | Each region owns, runs and changes its own RIE: NW Genomics in the North West, Leeds GLH in NE&Y. NHS England runs GOMS. |
| Geographic distribution | The RIEs sit in different regions and exchange only messages, over the bridges. |
| Emergent behaviour | Delivery from any partner to any other comes from the bridges and routing rules together. No single RIE, nor GOMS, provides it. |
| Evolutionary development | The network grows one system at a time: add an RIE (or another system such as GOMS), a bridge and routing rules. Existing interfaces do not change. |
{:.grid}

Because no engine controls the others, the network depends on what they agree to share: the
canonical data model (the NW Genomics FHIR IG), the Messaging Bridge, and routing rules that each
engine keeps in step with its partners. That agreement, not a central hub, is what holds the system
of systems together.

##### An analogy: a computer network

The arrangement works like a computer network. Each RIE is a **router**. NHS Trust systems and
laboratory LIMS are the **local devices** on its network. Like a mesh Wi-Fi network, the routers
link directly to each other, and another region can be added as one more router. Each link is a
Messaging Bridge, including the link to a national system such as NHS England GOMS.

| Computer network | Regional diagnostics |
|---|---|
| Local devices | NHS Trust systems (EPR, TIE) and laboratory LIMS |
| Local network | A region, for example the North West or NE&Y |
| Router | An RIE instance |
| Routing table | The RIE's Dynamic Router rules |
| Router to router link | RIE to RIE: a [Messaging Bridge](#8-messaging-bridge-joining-two-integration-engines) |
| Link to another network | NHS England GOMS, joined by a Messaging Bridge (the RIE's Messaging Gateway) |
| Common protocol | The canonical data model (NW Genomics FHIR IG) |
{:.grid}

A device on a local network does not need to know where every other device is. It sends traffic
to its router, which delivers locally and sends everything else to the router that serves it. In the
same way, a Trust or LIMS connects once to its RIE. The RIE delivers within the region and forwards
everything else over the bridge. Devices are not affected when a link is added or changed. Only the
routing table changes.

In Enterprise Integration Patterns terms it is a network of
[Message Brokers](https://www.enterpriseintegrationpatterns.com/patterns/messaging/MessageBroker.html):
each broker routes messages within its own domain and passes the rest to the broker that serves
the destination.
Because every engine uses the canonical model, forwarding needs no extra translation. Each region
keeps control of its own connections, and no single national hub is needed. Adding a region means
connecting one more engine and adding routing rules. Existing interfaces do not change.

For a worked example, see the [Trans-Pennine Messaging Bridge](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/TestDirectory.md#trans-pennine-example-messaging-bridge),
which joins the North West and NE&Y network maps.

We believe these patterns are very similar to those used by the National Pathology Exchange
(NPEx, Labgnostic). The RIE could provide the same capability for genomics, with the added
advantage that the code is NHS owned. Organisations that prefer a supported commercial product
may see this differently.

> **Note: beyond genomics.** The RIE has also been tested with pathology messages from Digital
> Health and Care Wales (DHCW) and NHS England. The core patterns (translate, route, aggregate,
> and connect through a gateway to a canonical model) are very similar for pathology and
> radiology, so we believe the RIE could potentially be used for both. If the RIE were a
> commercial product, NPEx would be a potential competitor.

> **Railway analogy:** [Diagnostic 'Rail' Network: What's already on our network](DiagnosticRailNetwork.html#whats-already-on-our-network) · [Diagnostic 'Rail' Network: The Transpennine Link (HS3)](DiagnosticRailNetwork.html#the-transpennine-link-hs3)

#### 9. REST API: share persisted data as resources

The [FHIR RESTful API](https://hl7.org/fhir/R4/http.html) is the main use of FHIR as an integration
pattern. In messaging, the sender pushes each message to its recipients. With a REST API, the data stays
where it is persisted, and each consumer reads or searches it when it needs it. The API is resource
based: each report, result and specimen is a resource (`DiagnosticReport`, `Observation`, `Specimen`)
with its own address.

At present we use the pattern to share persisted data, not to populate it. Orders and reports still reach
each system by messaging (patterns 1 to 8). The REST API makes what has been stored available to others.

![REST API: persisted data shared as resources](rie-rest-api.svg)

- **What we mean.** EPRs and LIMS adopting the
  [HL7 Europe Health Data API](https://hl7.eu/fhir/health-data-api/1.0.0-ballot/en/) and the European
  Health Data Space (EHDS) data model. Any consumer, such as another EPR, a shared care record, decision
  support or the RIE's [Content Enricher](#4-message-enrichment-narrative-and-structured-results-in-one-report),
  then reads the data in the same way, whoever the supplier is.
- **The alternative.** Adopting the [US Core](https://hl7.org/fhir/us/core/) APIs and their data model,
  instead of the EU standards. Some EPR suppliers already provide APIs of this kind.
- **Where NW Genomics is.** The NW LIMS don't have a FHIR API. The RIE populates a FHIR Repository from
  their messages, and the FHIR Repository provides the API for them. It follows the EU Health Data and
  Document API. Our FHIR resources, and our HL7 v2 segments, use EU Core and the EU Laboratory Report as
  the core of our [Canonical Data Model](#5-canonical-data-model-the-reason-the-other-patterns-stay-simple).

**Documents are resources too.** Reports shared as documents, such as PDFs and FHIR Documents, use the
same RESTful approach, following [IHE MHD](https://profiles.ihe.net/ITI/MHD/) and the EU Health Document
API. The consumer works in two steps:

![REST API for documents: DocumentReference and the document](rie-rest-api-documents.svg)

1. It searches a Document Registry for the patient's `DocumentReference`s (IHE Find Document References
   [ITI-67]). The registry can be national, the National Record Locator (NRL), or regional, such as an
   IHE XDS or MHD shared care record.
2. It follows the attachment URL in the chosen `DocumentReference` and retrieves the document from the
   Document Repository (IHE Retrieve Document [ITI-68]). The same API returns a PDF or a FHIR Document.

So one API covers both structured data and documents, and the consumer doesn't need a different
interface for each kind of report.

[Event Messages](#10-event-message-notify-dont-send-the-document) build on this pattern: an event says
what has changed, and the REST API is where the receiver reads it. The [GOMS](#goms-national-order-entry)
and [Single Patient Record (UGR)](#single-patient-record-ugr) use cases share their orders and reports in the same way.

#### 10. Event Message: notify, don't send the document

An [Event Message](https://www.enterpriseintegrationpatterns.com/patterns/messaging/EventMessage.html) gives "reliable, asynchronous event notification
between applications". A [Document Message](https://www.enterpriseintegrationpatterns.com/patterns/messaging/DocumentMessage.html) is different: it
transfers a data structure. For an event, what matters is when it happens, not what it carries. Many
events carry almost nothing, and their arrival alone tells the receiver to act.

Patterns 1 to 8 move documents. The order (`OML_O21`) and the report (`ORU_R01`) travel across the
network, and each system along the way keeps its own copy. Event Messages are the next step. Once orders
and reports are held where every system can read them, the Order Placer and the Order Filler only need to
tell each other what has happened.

![Event Message: the Order Placer and Order Filler notify each other of events](rie-event-message.svg)

> **Note: the prerequisite is a shared record.** Orders and reports are held once, where both parties
> can read them: in the regional shared care records, in the NHS England Single Patient Record (UGR and
> PDM) or in the regional FHIR Repository. See
> [Chapter 8](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/Diagnostics%20Interoperability%20Handbook/08-SharedCareRecordsAndSPR.md#diagnostic-reports-for-single-patient-record).

- **Events, not documents.** The Order Placer writes the order to the shared record and sends **Order
  Created**. The Order Filler reads the order and replies **Order Accepted** or **Order Rejected**. When
  it has written the report to the shared record, it sends **Order Completed**, and the Order Placer
  reads the report from there. Each event names the order and its new state, not its contents. In FHIR
  these states are the `Task.status` values `requested`, `accepted`, `rejected` and `completed`.
- **A conversation.** The events about one order form a
  [conversation](https://www.enterpriseintegrationpatterns.com/patterns/conversation/index.html), "an exchange of related messages". The Order Placer
  subscribes to its order and is told of each change
  ([Subscribe-Notify](https://www.enterpriseintegrationpatterns.com/patterns/conversation/SubscribeNotify.html)). It doesn't have to keep asking
  ([Polling](https://www.enterpriseintegrationpatterns.com/patterns/conversation/Polling.html)), which is what NHS England GOMS needs today (Task polling,
  see the [Messaging Gateway](#3-messaging-gateway-one-way-to-reach-every-external-api)).
- **The RIE's part.** The RIE routes events with the same
  [Dynamic Router](#2-dynamic-router-one-inbound-channel-many-destinations), and a
  [Message Dispatcher](#6-message-dispatcher-one-message-many-systems) can tell several parties at once.
  Events are small, so a [Messaging Bridge](#8-messaging-bridge-joining-two-integration-engines) carries
  them just as easily. The network already sends one event: the order status update (`O51`) across the
  bridge.

Because the order and the report are held in one place, there are no copies to drift out of step when a
report is amended. A new party, such as another shared care record, reads the record instead of needing a
feed of its own, and the network carries only what has changed.

#### 11. Wire Tap: an audit record of every exchange

A [Wire Tap](https://www.enterpriseintegrationpatterns.com/patterns/messaging/WireTap.html) inspects the
messages on a channel without changing them. It is a simple
[Recipient List](https://www.enterpriseintegrationpatterns.com/patterns/messaging/RecipientList.html) on the
channel: each message carries on along the main channel, and a copy goes to a second channel.

The RIE uses a Wire Tap to populate the **Audit Record Repository**. Every message exchange and every API
query that passes the RIE is tapped. The copy goes to an audit creator, which records the exchange as a
FHIR `AuditEvent`, following [IHE Basic Audit Log Patterns (BALP)](https://profiles.ihe.net/ITI/BALP/volume-1.html),
and sends it to the Audit Record Repository with IHE Record Audit Event [ITI-20]. The original exchange
carries on to its destination unchanged.

![Wire Tap: every message exchange and API query recorded in the Audit Record Repository](rie-wiretap-audit.svg)

| What is tapped | Where | What the audit record says |
|---|---|---|
| Message exchanges: orders, reports, status updates and events (HL7 v2 and FHIR Messages) | The Order Switch and Results Switch, the [Messaging Bridge](#8-messaging-bridge-joining-two-integration-engines) and the [Messaging Gateway](#3-messaging-gateway-one-way-to-reach-every-external-api) (for example to NHS England GOMS) | Who sent it, who received it, when, the message type (for example `OML_O21`, `ORU_R01`) and the patient it concerns |
| API queries: FHIR RESTful reads and searches | The RIE's FHIR server and the regional FHIR APIs in front of the FHIR Repository ([Chapter 15](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/Diagnostics%20Interoperability%20Handbook/15-GenomicClinicalRepository.md)) | Which client (and user, where known) asked, when, what was asked for, and the patient it concerns |
{:.grid}

Audit consumers, such as information governance, search the repository with IHE Retrieve ATNA Audit
Event [ITI-81] (`GET /AuditEvent`). They can answer the questions that matter for accountability: who sent
which patient's order or report, to whom, and when; and who looked at which patient's data. See
[Chapter 14: Audit logging](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/Diagnostics%20Interoperability%20Handbook/14-SecurityConsiderations.md#audit-logging).

The clinical content itself reaches the
[FHIR Repository](#4-message-enrichment-narrative-and-structured-results-in-one-report) and the
[shared care records](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/RegionalSharedCareRecords.md) through the
[Message Dispatcher](#6-message-dispatcher-one-message-many-systems). The Wire Tap records only that the
exchange happened.

**Beyond the RIE.** At present only the RIE taps its exchanges this way. The same approach could extend to
the other systems in the [system of systems](#7-system-of-systems-systems-built-from-systems):

- **NHS Trust TIEs** could tap the orders and reports they exchange with the RIE, and with their own EPR and
  EDMS.
- **Regional shared care records** built on IHE XDS already audit their transactions with
  [IHE ATNA](https://profiles.ihe.net/ITI/TF/Volume1/ch-9.html), which records each one with the same
  Record Audit Event [ITI-20].

If each system records to the same Audit Record Repository, or to repositories that can be searched
together, one patient's order or report could be followed from end to end: from the Trust, through the
RIE, to the laboratory and the shared care record.

### Use cases

#### dWGS: decentralised whole genome sequencing

NHS England is moving whole genome sequencing for rare and inherited disease from one central laboratory
to a distributed model (dWGS). The Requesting Genomic Laboratory (RGL) sends the samples and a national
digital manifest to the Sequencing Genomic Laboratory (SGL), which may be in another region. For NE&Y
patients, Leeds GLH is the RGL and NW Genomics is the SGL.

![dWGS use case](rie-uc-dwgs.svg)

1. Leeds GLH sends the digital manifest, a CSV file defined by the NHS England RGL to SGL SOP v1.0, to the
   NW RIE.
2. A [Message Translator](#1-message-translator-any-format-in-the-regional-standard-out) converts each
   row into the canonical order, a FHIR Message `O21`.
3. A [Dynamic Router](#2-dynamic-router-one-inbound-channel-many-destinations) sends it to the SGL as a
   sub-order (`LAB-35`).
4. A second Message Translator converts it to HL7 v2 for the SGL's LIMS: first to the NW canonical
   `OML^O21`, then to the `ORM^O01` that the NW Genomics LIMS takes. Here it is the Secondary LIMS,
   doing work sub-contracted by Leeds.

Leeds doesn't need an interface to the NW Genomics LIMS, and that LIMS doesn't need to read the national manifest. See
[dWGS](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/dWGS.md) for the field mapping and the proposed design.

Ideally, the first Translator would run in the NE&Y region, in the NE&Y RIE at Leeds GLH. This could
also be a micro RIE, like the [integration adaptor](#integration-adaptor-a-micro-rie). The sub-order would
then cross the [Messaging Bridge](#8-messaging-bridge-joining-two-integration-engines) as a FHIR Message,
the canonical model, and each region would translate only its own formats. The diagram above shows the
NW RIE doing both translations; the one below shows the first translation in the NE&Y region.

![dWGS with the first Translator in the NE&Y region](rie-uc-dwgs-ney.svg)

#### GOMS: national order entry

In the North West, every order goes to one master LIMS at NW Genomics, the **Primary LIMS**. It then
sends sub-orders (`LAB-35`) to the laboratory that does the work, the **Secondary LIMS** (in IHE ILW
terms, the Requestor and the Subcontractor). The Secondary LIMS can be a local LIMS, for example for
pharmacogenomics or H&I, or a laboratory in another region, reached over the network.
[dWGS](#dwgs-decentralised-whole-genome-sequencing) shows the same exchange from the other side: Leeds
GLH's sub-order reaching the NW Genomics LIMS, which there acts as the Secondary LIMS.

The NHS England Genomic Order Management Service (GOMS) is a national order entry service. NHS Trusts
whose EPR can't place orders (they have no order comms) can choose to enter their orders in GOMS
instead. The RIE picks up the North West's orders from there. This is planned; there is no integration
with GOMS yet.

![GOMS use case](rie-uc-goms.svg)

1. Trusts with order comms send each order (`LAB-1`) from the EPR, through their TIE, to the Order
   Switch.
2. For orders entered in GOMS, the RIE's
   [Messaging Gateway](#3-messaging-gateway-one-way-to-reach-every-external-api) polls GOMS for new
   `Task`s (`GET /Task`), retrieves each order and converts it to HL7 v2. From then on it is handled like
   any other order.
3. The Order Switch sends every order to the Primary LIMS.
4. The Primary LIMS sends its sub-orders back through the RIE. The Router sends each one to a Secondary LIMS, to
   another region over a Messaging Bridge or, in future, through GOMS to another GLH.

To the Primary LIMS, an order from GOMS looks the same as one from a Trust EPR, so adding GOMS needs no change to
the LIMS. Polling could later be replaced by NHS England's
[MNS Genomic Order Event](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/MNSGenomicOrderEvent.md), an
[Event Message](#10-event-message-notify-dont-send-the-document). At present, orders taken from GOMS are
for the proband only. See [GOMS](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/GenomicOrderManagementService.md) for the detail.

#### Single Patient Record (UGR)

Logically, the NHS England Single Patient Record (UGR), the Unified Genomic Record, is another shared
care record system. The RIE
sends it reports in the same way it sends them to the regional
[shared care records](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/RegionalSharedCareRecords.md). This is planned; there is no integration with the Single Patient Record (UGR) yet. Both phases start the same way:

1. The NW Genomics LIMS (the Primary LIMS and the Secondary LIMS) send each final report (`ORU_R01`) to the RIE.
   Its [Message Dispatcher](#6-message-dispatcher-one-message-many-systems) sends the report to the
   regional shared care records, as a document (a `DocumentReference` with the PDF, the content of an
   IHE ITI-105), and to the Single Patient Record (UGR) route.
2. A [Message Filter](https://www.enterpriseintegrationpatterns.com/patterns/messaging/Filter.html) passes on only the report types the Single Patient Record (UGR) takes: ctDNA reports at
   first.

**Phase 1: the PDF.**

![Single Patient Record (UGR) phase 1: the PDF](rie-uc-ugr-phase1.svg)

3. A [Messaging Gateway](#3-messaging-gateway-one-way-to-reach-every-external-api) sends the PDF to the
   Single Patient Record (UGR), using NHS England's custom FHIR interaction (a `DiagnosticReport` with the PDF attached).
4. The Single Patient Record (UGR), through an interaction like ITI-105, registers a pointer to the report with the National
   Record Locator (NRL) and stores a copy of the PDF in a national document repository.

**Phase 2: a FHIR Document.**

![Single Patient Record (UGR) phase 2: the FHIR Document](rie-uc-ugr-phase2.svg)

3. From the same filter, a
   [Content Enricher](#4-message-enrichment-narrative-and-structured-results-in-one-report) adds the
   structured results held in the FHIR Repository, such as reportable variants, and builds a FHIR
   Document.
4. A Messaging Gateway sends the FHIR Document to the Single Patient Record (UGR), again by a custom FHIR interaction.
5. The Single Patient Record (UGR) persists it in the Patient Data Manager (PDM).

Because the report is the one the regional shared care records already get, the Single Patient Record (UGR) adds a filter, an
enricher and a gateway to the RIE, not a new feed from each LIMS. Widening either phase to more report
types means changing the filter. See [ctDNA UGR](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/ctDNAUGR.md) and [UGR Delivery](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/UGRDelivery.md).

> **Railway analogy:** [Diagnostic 'Rail' Network: Depots and yards: where the UGR fits](DiagnosticRailNetwork.html#depots-and-yards-where-the-ugr-fits)

#### MNS: push the notification, pull the data

The NHS England Multicast Notification Service (MNS) builds on
[Event Message](#10-event-message-notify-dont-send-the-document). GOMS and the Single Patient Record (UGR), the two use cases
above, share orders and reports as data and documents, through FHIR RESTful APIs. They provide the
shared record that Event Messages need. MNS adds the notification. Used together, MNS **pushes** a
notification and the receiver **pulls** the event and the data from GOMS or the Single Patient Record (UGR). Nothing large crosses the network until someone
needs it.

![MNS use case](rie-uc-mns.svg)

An event reaches the receiver in two interactions. MNS is a lightweight notification service: its
notification says only that something has changed, and where. The event itself is a FHIR `Task`, such
as Order Completed or Order Created, which the receiver retrieves from GOMS. The `Task` holds the links
to the data the event is about: the report in the Single Patient Record (UGR), or the order in GOMS.

The [integration adaptor](#integration-adaptor-a-micro-rie) can work this way for
reports:

1. It receives a notification from MNS that an order is completed.
2. It retrieves the event, the FHIR `Task` (Order Completed).
3. It follows the `Task`'s link and pulls the report from the Single Patient Record (UGR).
4. It converts the report to HL7 v2 and sends it to the EPR (and the local EDMS, and so on).

NW Genomics will follow a similar pattern for orders:

1. The RIE receives a notification from MNS that an order has been created.
2. It retrieves the event, the FHIR `Task` (Order Created).
3. It follows the `Task`'s link and pulls the order from GOMS.
4. It converts the order to HL7 v2 and sends it to the LIMS.

This replaces polling: today the RIE has to keep asking GOMS for new `Task`s (see
[GOMS](#goms-national-order-entry)). MNS's Genomic Order Event, in private beta, is published by GOMS
and carries only a reference to the changed resource, so every notification is followed by a pull. See
[MNS Genomic Order Event](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/MNSGenomicOrderEvent.md) for a review, and for why the RIE is likely to need
more general event notification as well.

#### Integration adaptor: a micro RIE

The integration adaptor is a micro version of the RIE for NHS Trusts. It does two jobs the Trust's own
systems can't: it translates the Trust's HL7 v2 to and from FHIR, and it handles the
[MNS](#mns-push-the-notification-pull-the-data) pattern, taking the notification and pulling the event
and the data. The Trust's EPR, EDMS and TIE carry on with HL7 v2.

![Integration adaptor use case](rie-uc-trust.svg)

1. The Trust's TIE converts its local HL7 v2 to and from NW standard HL7 v2. The Trust team does this
   with skills it already has.
2. The adaptor converts NW standard HL7 v2 to and from FHIR. It sends orders as FHIR Messages to NW
   Genomics, or to GOMS.
3. For reports, it takes the MNS notification, retrieves the `Task` from GOMS and pulls the report from
   the Single Patient Record (UGR), then converts it to HL7 v2 for the TIE (see [MNS](#mns-push-the-notification-pull-the-data)).

The adaptor can sit in the NHS Trust or in the region, serving several Trusts. In a Trust that already
runs Health Connect, it is one more production on the existing TIE. Trusts without Health Connect could
run it on
[InterSystems Health Connect Cloud](https://docs.intersystems.com/services/csp/docbook/DocBook.UI.Page.cls?KEY=HCC_intro),
or use a regional adaptor. Alder Hey and Liverpool Women's already use an adaptor for translation, built
on Apache Camel in a Docker container.

### Summary

| Need | How the RIE meets it |
|---|---|
| Connect many LIMS, analysers and partner GLHs | Message Translator per system, to one canonical model |
| Deliver to the right Trust, LIMS or GLH | Dynamic Router driven by rules, not new interfaces |
| Use NHS England GOMS, FHIR repositories, IHE XDS | Messaging Gateway, so the choice is configuration |
| Deliver outside the region | Forward to a partner RIE over a Messaging Bridge, using routing rules |
| Reports with narrative and structured results | Message enrichment: stored results from the FHIR Repository added to the attested report as it passes the Results Switch |
| Standards compliance (NHS, EU, international) | Canonical Data Model: the NW Genomics FHIR IG |
| Share stored orders, reports and results with any system | REST API: the HL7 Europe Health Data API and the EHDS model (or US Core); for the NW LIMS, provided by the FHIR Repository |
| Placer and Filler kept in step without copying documents | Event Messages (Order Created, Accepted, Rejected, Completed), once orders and reports are held in a shared record |
| Accountability: who sent, received or viewed which patient's data | Wire Tap on every message exchange and API query, recorded as IHE BALP `AuditEvent`s in the Audit Record Repository |
| Low cost of adoption for Trusts | Runs on Health Connect, on site or in the cloud |
{:.grid}

The RIE gives North West Genomics, and potentially other GMSAs and NHS Trusts, one NHS owned,
standards based route for genomic orders and reports. It already works with today's HL7 v2
systems, and it is ready for NHS England's national genomic services.

### Further reading

- [Regional Integration Engine (RIE)](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/overview.md)
- [Genomic Order Management Service](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/GenomicOrderManagementService.md)
- [dWGS](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/dWGS.md) and [BCR-ABL1 Monitoring (Cepheid)](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/BCRABLMonitoring.md)
- [Regional Shared Care Records](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/RegionalSharedCareRecords.md)
- [Data Security and Validation](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/DataSecurity.md)
