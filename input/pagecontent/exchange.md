<div class="alert alert-info" role="alert">
This page is published from Chapter 6: Health (Diagnostics) Implementation Patterns of the Health Interoperability Handbook, which also gives the business case.
Edit the handbook, not this page.
</div>

Diagnostic Integration Patterns are the patterns the NW Genomics Regional Integration Engine (RIE) is
built from. Most are [Enterprise Integration Patterns](https://www.enterpriseintegrationpatterns.com/),
applied to diagnostic orders and reports; each is shown with the NW Genomics systems that use it. The
use cases that follow show how they combine for NHS England integration.

### Three kinds of message: command, event and document

Enterprise Integration Patterns names three kinds of message, by what the sender intends the receiver to do
with it. All three are in use in health today:

| Kind | The sender is saying | Today (HL7 v2 and IHE) |
|---|---|---|
| [**Command Message**](https://www.enterpriseintegrationpatterns.com/patterns/messaging/CommandMessage.html) | "Do this." The receiver is asked to carry out an action. | **Orders**: `OML_O21` (IHE LTW LAB-1), and for radiology `OMG_O19` (IHE RAD-2), including requests to cancel (`ORC-1` = `CA`). **Queries**: IHE Patient Demographics Query [ITI-21] and PIX Query [ITI-9]. |
| [**Event Message**](https://www.enterpriseintegrationpatterns.com/patterns/messaging/EventMessage.html) | "This has happened." The receiver decides whether and how to react. | **Patients and encounters**: HL7 v2 ADT, such as admit (`ADT^A01`), discharge (`ADT^A03`) and merge (`ADT^A40`), as profiled by IHE PAM, and in FHIR by IHE PEM. **Orders**: order status, such as accepted or rejected (`OSU_O51`). **Specimens**: IHE Specimen Event Tracking (SET) events (LAB-40), such as collected, departed, arrived and accepted (IHE Trial Implementation). **National**: NHS England Multicast Notification Service (MNS) events. |
| [**Document Message**](https://www.enterpriseintegrationpatterns.com/patterns/messaging/DocumentMessage.html) | "Here is the data." The data structure itself is what is being transferred. | **Reports**: `ORU_R01` (IHE LTW LAB-3). **Documents**: `MDM_T02` with a PDF, IHE XDS Provide and Register [ITI-41] and Simplified Publish [ITI-105], and FHIR Documents, as sent to the [Single Patient Record (UGR)](#single-patient-record-ugr). |
{:.grid}

The diagram follows one laboratory order through the three kinds: the order is placed, accepted or rejected,
and the report is issued.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-message-kinds.svg" alt="Three kinds of message, with HL7 v2 examples in use today"/>
<br clear="all"/>
<p class="figureTitle">Three kinds of message, with HL7 v2 examples in use today</p>

In practice one HL7 v2 message often does more than one job. The new order (`OML_O21`) is a command in intent,
"do this test", but it carries the whole order, so it travels as a document. The final report (`ORU_R01`) is a
document, and its arrival is also the event "the report has been issued". That is why HL7 v2 is described as
full payload messaging: the message is the event.

#### Refactoring: from document messages to events and FHIR REST APIs

Events already exist, and so do commands. What the refactoring changes is mostly the **document messages**.
Today the order and the report each travel in full, and every system along the way keeps its own copy. The
refactoring replaces each document message with two things:

- an **event message**, saying what has happened, such as the order has been placed or the report has been
  issued, with little or no clinical content; and
- a **FHIR RESTful query API**, where the receiver reads the order or the report when it needs it
  ([REST API](APIPatterns.html#1-rest-api-share-persisted-data-as-resources)).

**FHIR REST APIs are the prerequisite.** An event saying "the report has been issued" is only useful if the
receiver can then read the report. So the order has to be readable where the Order Placer holds it, and the
report where the Order Filler holds it, or in a shared care record or FHIR Repository that holds it for them.
Where a system has no FHIR API, one can be provided for it: the NW Genomics FHIR Repository provides the API for
the NW LIMS. Without the APIs, there is nothing for an event to
point to, and the document messages have to stay.

[HL7 FHIR Clinical Order Workflows (CoW)](https://build.fhir.org/ig/HL7/fhir-cow-ig/en/index.html) describes
where this refactoring leads for orders. CoW is a framework for request and fulfilment workflows, drawn from the
[FHIR Workflow](https://hl7.org/fhir/workflow.html) module. It supports both RESTful exchange (Tasks, optionally
with Subscriptions) and messaging, with the same data model in either. The same three kinds of message remain,
but each changes:

| Kind | What changes with CoW | In a laboratory order with CoW |
|---|---|---|
| **Command** | A command becomes a `Task`, delivered as an event. The order is held once, as a `ServiceRequest` on the Order Placer's FHIR server, and only the party that created a request may change it. A shared **Coordination Task**, on the Order Placer's or the Order Filler's FHIR server as the two agree, asks for the work to be done. | **Order placed.** The Order Placer creates the `ServiceRequest` and a Coordination Task with status `requested`. The Order Filler is told of the new Task as an event, then reads the order, the `ServiceRequest`, with a RESTful `GET`. |
| **Event** | An event is a change to the Coordination Task, and the other party is told of it. | **Order accepted, rejected or completed.** The Order Filler sets the Coordination Task to `accepted` or `rejected`, and to `completed` when the report has been issued. The Order Placer is told by a FHIR Subscription notification, or by a FHIR Event Message with the `Task` in `MessageHeader.focus`.<br/>**Specimen arrived.** The Order Filler updates the Coordination Task's `Task.businessStatus`, for example to `sample-received`, the value GOMS uses. `Task.status` doesn't change. The Order Placer is told in the same way. The HL7 v2 equivalent is `S42` (IHE SET LAB-40), which is at Trial Implementation.  |
| **Document** | The report isn't sent. The Order Filler makes it available on its own FHIR server, and the Order Placer is told it is there: a document notification, with no clinical content. | **Report issued.** The Order Filler publishes the `DiagnosticReport`, or a FHIR Document, with a `DocumentReference`, and references it from the Coordination Task's `Task.output`. The Order Placer is notified that a report is available, the FHIR form of `MDM_T01`, as profiled by [IHE Document Subscription for Mobile (DSUBm)](https://profiles.ihe.net/ITI/DSUBm/). It then reads the report with a RESTful `GET` (IHE MHD [ITI-68] for a document), and may keep its own copy. The regional shared care records subscribe in the same way, and read the report when they are told it is available. |
{:.grid}

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-message-kinds-cow.svg" alt="The three kinds of message with HL7 FHIR Clinical Order Workflows"/>
<br clear="all"/>
<p class="figureTitle">The three kinds of message with HL7 FHIR Clinical Order Workflows</p>

So each step is an event message followed by a RESTful read: the order and the report stay where they are held,
and the Order Placer and the Order Filler only tell each other what has happened. This is pattern 10,
[Event Message](#10-event-message-notify-dont-send-the-document). CoW is at ballot (1.0.0-ballot, trial use), so
this is a direction rather than something to build on today. 

#### Messaging, REST and FHIR: what replaces what

Three points are often confused.

**Pipes and topics are both messaging.** A message can be sent on a
[point-to-point channel](#1-message-channel-the-pipe-between-two-systems), where the sender addresses one
receiver, as with an MLLP connection or a MESH mailbox. Or it can be published to a topic, where whoever has
subscribed receives it, as with MNS or FHIR Subscriptions
([Publish-Subscribe Channel](#11-publish-subscribe-channel-every-subscriber-gets-the-event), and
*Topic-Based Subscriptions* (Health Interoperability Handbook)). The kind of message, command, event or document, does not
depend on the kind of channel.

**REST doesn't replace messaging.** A REST API shares what a system has persisted: a consumer reads or searches
it when it needs it ([Diagnostic API Patterns: API Implementation Patterns](APIPatterns.html)). It does not
move work from one organisation to another, or tell anyone that something has happened. The two work together:
an event message says what has changed, and the REST API is where the receiver reads it. MNS and the NHS
England Patient Data Manager (PDM) already work this way.

**FHIR doesn't replace HL7 v2, in the sense usually meant.** This is the same point. FHIR is a data model
that can be exchanged in several ways: REST, FHIR Messaging, FHIR Documents and Subscriptions. Swapping an
`OML_O21` for a FHIR Message, as GOMS does, changes the format, not the architecture: it is still a document
message on a pipe, and every system along the way still keeps its own copy of the order. That is why the
Pathology to Genomics Reflex plan keeps HL7 v2 for now, rather than
replacing it like for like.

### How it works: fourteen proven patterns

The RIE is built from established
[Enterprise Integration Patterns](https://www.enterpriseintegrationpatterns.com/), the common
language integration architects use worldwide. The diagrams follow the same notation. Grey boxes
are systems, pipes are message channels, yellow boxes are patterns, and the small token on each
pipe shows the message format. Most are Enterprise Integration Patterns. Pattern 8, System of
Systems, comes from systems engineering and describes how systems are built from other systems.
Pattern 14, Gossip, comes from distributed systems, and keeps the engines' knowledge of each other's
destinations in step. The patterns for sharing data and documents through APIs, REST API, API Gateway and API
Composition, are in [Diagnostic API Patterns: API Implementation Patterns](APIPatterns.html).

#### The general pattern

Across the use cases one pattern emerged:

- **Source to destination** following the canonical model, in practice the NW standard HL7 v2.
- A [Message Dispatcher](#7-message-dispatcher-one-message-many-systems) also sends a copy of each message to an **aggregate in a FHIR repository**.

```mermaid
flowchart LR
    S["Source<br/>(Trust EPR, LIMS,<br/>analytic pipeline)"]
    RIE["Regional Integration Engine"]
    D["Destination<br/>(LIMS, Trust EPR)"]
    FR[("FHIR repository<br/>aggregate")]
    C["Consumers<br/>(shared care records,<br/>national services)"]

    S -- "canonical model<br/>NW standard HL7 v2" --> RIE
    RIE -- "canonical model<br/>NW standard HL7 v2" --> D
    RIE -. "copy (Message Dispatcher)" .-> FR
    FR -- "FHIR RESTful" --> C
```

The FHIR repository was off the shelf and came with a comprehensive FHIR
RESTful API. That makes it very close to providing the
[HL7 Europe / IHE Euridice EU Health Data API](https://build.fhir.org/ig/euridice-org/eu-health-data-api/en/index.html).

The repository also feeds back into the messages. A hospital needs the
Account Number (Hospital Spell) and Placer Order Number to file a report
against the right spell and order. Where a report arrives without them, the
integration engine looks them up in the repository and adds them (see
[Content Enricher](#5-message-enrichment-narrative-and-structured-results-in-one-report)).

#### 1. Message Channel: the pipe between two systems

A [Message Channel](https://www.enterpriseintegrationpatterns.com/patterns/messaging/MessageChannel.html)
connects one system to another. The sender puts a message on the channel and the receiver takes it off.
Neither needs to know how the other works, only the channel and the message format.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-channel.svg" alt="Message Channel: the pipe between two systems"/>
<br clear="all"/>
<p class="figureTitle">Message Channel: the pipe between two systems</p>

NHS England's
[Message Exchange for Social Care and Health (MESH)](https://digital.nhs.uk/developer/api-catalogue/message-exchange-for-social-care-and-health-api)
is an example. Each organisation has a mailbox; MESH stores each message and forwards it to the
recipient's mailbox, and the recipient collects it when it is ready.

A channel on its own only carries messages from one system to another. Most of the patterns that follow
need an integration engine on the channel: a Trust integration engine (TIE), or the RIE. A Regional
Integration Engine is often implemented using the same middleware solutions used to deliver a TIE. The
NW Genomics RIE, for example, runs on InterSystems Health Connect, which many NHS Trusts already use as
their TIE.

#### 2. Message Translator: any format in, the regional standard out

The [Message Translator](https://www.enterpriseintegrationpatterns.com/patterns/messaging/MessageTranslator.html)
converts each system's format into the regional standard, and back again.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-translator.svg" alt="Message Translator"/>
<br clear="all"/>
<p class="figureTitle">Message Translator</p>

| From | To | Example |
|---|---|---|
| HL7 v2 | FHIR Message | Primary or Secondary LIMS reports (`ORU_R01`) delivered to Trusts as FHIR |
| FHIR Message | HL7 v2 | Trust or GOMS orders delivered to a LIMS that only accepts HL7 v2 |
| CSV | FHIR Message | Digital Whole Genome Sequencing (dWGS) manifests from a partner GLH |
| ASTM | FHIR Message | Cepheid GeneXpert analyser results (for example BCR-ABL1 monitoring) |
{:.grid}

Each laboratory system needs only one translator, written by the people who know that system
best.

In Domain Driven Design terms a Message Translator is an
[Anti-Corruption Layer](https://learn.microsoft.com/en-us/azure/architecture/patterns/anti-corruption-layer):
a translating layer at the boundary between two systems, which stops one system's model leaking into
the other's. Each LIMS keeps its own model, the network keeps the canonical model, and only the
translator knows both. See
[Informatics and Implementation Models: a ubiquitous language problem](InformaticsModels.html#a-ubiquitous-language-problem).

> **Railway analogy:** [Diagnostic 'Rail' Network: Steam, diesel and electric](DiagnosticRailNetwork.html#steam-diesel-and-electric)

#### 3. Content-Based Router: one inbound channel, many destinations

The [Content-Based Router](https://www.enterpriseintegrationpatterns.com/patterns/messaging/ContentBasedRouter.html)
decides where each order or report goes by looking at what the message says. The NW RIE routes on the
event (an order, report, document or order status update), the receiving facility (`MSH-6`), the test
code (`OBR-4`) and the requesting organisation (`ORC-21`) and its ICB.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-router.svg" alt="Content-Based Router"/>
<br clear="all"/>
<p class="figureTitle">Content-Based Router</p>

A FHIR or HL7 v2 message can be routed to the right LIMS (for example the Primary LIMS for variant testing,
or a Secondary LIMS for pharmacogenomics), or to the right NHS Trust TIE or EPR. Adding a new Trust or
laboratory means adding a routing rule. Existing interfaces do not change.

The rules are held as data where possible. Each destination is a FHIR `Endpoint`, and the tests it takes
are a `ValueSet` (for example, StarLIMS takes the tests in `StarLIMSOrders` for requesters in one ICB).
The router is generated from these resources, so people can read the same rules the router uses. 

**One report, several recipients: the Recipient List.** A report often goes to more than one place: the
NHS Trust that ordered it, and also, when the content calls for it, a partner GLH, the haemato-oncology
service, NHS England or the original order placer of a reflex order. The RIE works out that list for each
message from its content. In Enterprise Integration Patterns terms this is a
[Recipient List](https://www.enterpriseintegrationpatterns.com/patterns/messaging/RecipientList.html). A
[Message Filter](#13-message-filter-only-what-each-recipient-should-receive) then decides whether each
recipient should receive it, such as a shared care record that takes only cancer reports.

**Not yet a Dynamic Router.** In a
[Dynamic Router](https://www.enterpriseintegrationpatterns.com/patterns/messaging/DynamicRouter.html) each
recipient tells the router which messages it wants, over a control channel, and the router's rules change
as recipients come and go. The RIE's rules are changed by the integration team instead. FHIR Subscription
would add the Dynamic Router: a system registers a `Subscription` (for example, order status updates for
its own ODS code), and that registration is its routing rule. See
[Publish-Subscribe Channel](#11-publish-subscribe-channel-every-subscriber-gets-the-event).

> **Railway analogy:** [Diagnostic 'Rail' Network: Which station takes which train](DiagnosticRailNetwork.html#which-station-takes-which-train)

#### 4. Messaging Gateway: one way to reach every external API

The [Messaging Gateway](https://www.enterpriseintegrationpatterns.com/patterns/messaging/MessagingGateway.html)
hides the details of each external system's API. Inside the RIE, everything is a FHIR Message.
The gateway does the rest.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-gateway.svg" alt="Messaging Gateway"/>
<br clear="all"/>
<p class="figureTitle">Messaging Gateway</p>

- **NHS England GOMS**: FHIR RESTful transactions and `Task` polling, secured with OAuth2. This is
  how the RIE will connect to the Genomic Order Management Service.
- **FHIR repositories**: FHIR RESTful, for example the optional regional FHIR repository.
- **IHE XDS**: XML SOAP (ITI-41), or the FHIR based IHE MHD equivalent (ITI-105), for shared care
  records.

Because the gateway is separate, the RIE can switch a partner from direct FHIR Messaging to GOMS
by changing a setting. The rest of the RIE does not change.

#### 5. Message enrichment: narrative and structured results in one report

The [Content Enricher](https://www.enterpriseintegrationpatterns.com/patterns/messaging/DataEnricher.html)
adds data the sender didn't include, looked up from somewhere else. In the RIE, that somewhere
else is the FHIR Repository, and the data is structured results stored earlier on the same
order. Because the result arrives separately and is joined to the report later, this is also an
[Aggregator](https://www.enterpriseintegrationpatterns.com/patterns/messaging/Aggregator.html):
two messages about the same order become one report.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-enricher.svg" alt="Content Enricher"/>
<br clear="all"/>
<p class="figureTitle">Content Enricher</p>

**Every message that passes a switch leaves a copy in the yard.** The RIE appears on the network
twice, as the Order Switch and the Results Switch. Each switch's
[Message Dispatcher](#7-message-dispatcher-one-message-many-systems) writes a copy of every message passing
it into the FHIR Repository: orders, sub-orders and work orders from the
Order Switch, and reports and results from the Results Switch. The FHIR Repository is the rail
yard beside the line. Wagons from earlier trains wait in its sidings.

**The patient's genomic record is assembled during the pathway.** No single message carries the whole
test request, so the repository builds it up as each message passes, correlated on the patient,
order and specimen identifiers (the aggregate of
[Informatics and Implementation Models](InformaticsModels.html#assembling-the-aggregate-from-many-messages)). Enrichment reads
from that assembled genomic record: by the time the report arrives, the order, sub-orders, work orders,
specimens and structured results for the same request are already there. 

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
Single Patient Record (UGR) needs. Most LIMS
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
order on as it arrived. 

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-enricher-order.svg" alt="Content Enricher: order enriched with the pathology report"/>
<br clear="all"/>
<p class="figureTitle">Content Enricher: order enriched with the pathology report</p>

> **Railway analogy:** [Diagnostic 'Rail' Network: Depots and yards: where the UGR fits](DiagnosticRailNetwork.html#depots-and-yards-where-the-ugr-fits)

#### 6. Canonical Data Model: the reason the other patterns stay simple

The [Canonical Data Model](https://www.enterpriseintegrationpatterns.com/patterns/messaging/CanonicalDataModel.html)
is one shared data model that every system translates to and from. It does not belong to any one
EPR or LIMS.

> **Note: this is not the FDP Canonical Data Model.** The canonical data model here is not the NHS
> England Federated Data Platform (FDP) Canonical Data Model. It is an NHS superset of that model for
> diagnostics. 

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-canonical.svg" alt="Canonical Data Model"/>
<br clear="all"/>
<p class="figureTitle">Canonical Data Model</p>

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

#### 7. Message Dispatcher: one message, many systems

A [Message Dispatcher](https://www.enterpriseintegrationpatterns.com/patterns/messaging/MessageDispatcher.html)
consumes messages from one channel and hands each to the performer that processes it. It is the
simplest way to join separate systems, and every Trust integration engine (TIE) already works this way.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-dispatcher.svg" alt="Message Dispatcher"/>
<br clear="all"/>
<p class="figureTitle">Message Dispatcher</p>

For example, a TIE takes a laboratory report (`ORU_R01`) and files it in two systems: the EPR, which
records the structured result, and the electronic document management system (EDMS), which keeps the
report as a document. The EPR and the EDMS are each systems in their own right, from different
suppliers, and each works without the other. The TIE's dispatcher hands the report to an EPR performer
and an EDMS performer, so the report appears in both.

Strictly, a dispatcher gives each message to one performer. Because the same report goes to both, the
TIE pairs the dispatcher with a
[Recipient List](https://www.enterpriseintegrationpatterns.com/patterns/messaging/RecipientList.html).

Joined this way, the EPR, the EDMS and the TIE form a small
[system of systems](#8-system-of-systems-systems-built-from-systems). The RIE builds on the same idea.
A [Publish-Subscribe Channel](#11-publish-subscribe-channel-every-subscriber-gets-the-event), such as
FHIR Subscription, can enhance it: recipients subscribe to what they need, rather than being listed in
the dispatcher.

The North West RIE uses the same pattern at regional scale. NHS Trusts send laboratory orders
(`OML_O21`) through their TIEs to one inbound channel on the RIE. The Order Message Dispatcher hands each
order to a FHIR performer, which files it in the FHIR Repository, and to a LIMS performer, which places it
in the laboratory LIMS.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-dispatcher-nw.svg" alt="Message Dispatcher: the NW RIE filing a Trust order in the FHIR Repository and the LIMS"/>
<br clear="all"/>
<p class="figureTitle">Message Dispatcher: the NW RIE filing a Trust order in the FHIR Repository and the LIMS</p>

Reports flow back the same way. The laboratory LIMS sends each report (`ORU_R01`) to one inbound channel
on the RIE. The Report Message Dispatcher hands it to three performers: one returns it to the requesting
NHS Trust's TIE, which files it in the EPR and the EDMS; one files it in the FHIR Repository; and one
publishes it as a document to the regional shared care records.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-dispatcher-nw-report.svg" alt="Message Dispatcher: the NW RIE filing a LIMS report with the Trust, the FHIR Repository and the shared care records"/>
<br clear="all"/>
<p class="figureTitle">Message Dispatcher: the NW RIE filing a LIMS report with the Trust, the FHIR Repository and the shared care records</p>

#### 8. System of Systems: systems built from systems

A [System of Systems](https://en.wikipedia.org/wiki/System_of_systems) is a set of systems that each
work on their own, often owned and run by different organisations, joined so that together they
deliver something none of them can deliver alone. Integration engines build systems this way.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-system-of-systems.svg" alt="System of Systems: systems built from systems"/>
<br clear="all"/>
<p class="figureTitle">System of Systems: systems built from systems</p>

The diagram joins the three
[Message Dispatcher](#7-message-dispatcher-one-message-many-systems) diagrams. It uses the same layout as the
North West network map: orders go out on the right and reports come back
on the left.

- **A Trust integration engine (TIE).** A TIE takes a laboratory report and files it in the EPR and in
  the electronic document management system (EDMS), each a system in its own right. Joined by the TIE's
  Message Dispatcher, they form a small system of systems: the NHS Trust.
- **The Order Switch.** The Trust's TIE sends each order (`OML_O21`) to the RIE's Order Message
  Dispatcher, which places it in the laboratory LIMS and files a copy in the FHIR Repository. A
  [Content-Based Router](#3-content-based-router-one-inbound-channel-many-destinations) picks the LIMS that does the
  test (the Primary LIMS or a Secondary LIMS). On the network map this is the **Order Switch**.
- **The Results Switch.** The LIMS sends each report (`ORU_R01`) to the RIE's Report Message Dispatcher,
  which returns it to the Trust's TIE, files it in the FHIR Repository and publishes it to the shared care
  records. On the network map this is the **Results Switch**.

Each of these is a system of its own, and the Trust is a system of systems itself. The RIE, connecting
them through its two dispatchers, is a system of systems too: the
North West Diagnostic Network. The network map draws the whole
network this way, with more Order Placers, more laboratories and more shared care records.

The [Messaging Bridge](#9-messaging-bridge-joining-two-integration-engines) takes this a scale further,
joining one system of systems to another.

#### 9. Messaging Bridge: joining two integration engines

The Messaging Bridge is how one [system of systems](#8-system-of-systems-systems-built-from-systems) joins another. The link between two RIEs is a
[Messaging Bridge](https://www.enterpriseintegrationpatterns.com/patterns/messaging/MessagingBridge.html):
it connects two separate messaging systems, each with its own channels and routing, so that a
message on one carries on as a message on the other. Neither engine sees inside the other. Each
treats the other region as one more destination in its routing rules, and hands it the message in
the canonical model.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-bridge.svg" alt="Messaging Bridge: the NW and NE&Y RIEs"/>
<br clear="all"/>
<p class="figureTitle">Messaging Bridge: the NW and NE&Y RIEs</p>

Inside each region, the links to NHS Trusts and to the GLH LIMS are HL7 v2. Each RIE has a
[Message Translator](#2-message-translator-any-format-in-the-regional-standard-out) that converts
HL7 v2 to and from FHIR, so only the bridge itself carries FHIR. We chose FHIR for the bridge because
its data model is wider than HL7 v2's, leaving room to grow. At present, though, only data items
modelled in both HL7 v2 and FHIR are used, so a message converted from HL7 v2, sent over the bridge
and converted back loses nothing.

The first bridge joins the NW Genomics RIE and the NE&Y RIE at Leeds GLH. Each engine has a channel
to the bridge and a channel from it, one for each direction:

- **What crosses it.** Orders and sub-orders (`LAB-1`, `LAB-35`) from either region for a laboratory
  in the other, the results and reports for them (`LAB-3`, `LAB-36`), order status updates, and Leeds
  GLH's decentralised whole genome sequencing (dWGS) manifests, converted to orders on the NE&Y side.
- **How.** FHIR Messages (`$process-message`) over a secure, authenticated HTTPS connection between
  the two sites. HL7 v2 over HTTPS is kept, enabled, as an
  alternative.
- **Routing.** Each engine's Content-Based Router knows which GLHs are reached over the bridge. An order or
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
system: a network spanning the North. As more
regions add an RIE and a bridge, it grows again.

The systems need not all be RIEs. NHS England GOMS is a national system with its own workflow (FHIR
RESTful `Task`s), used by North Thames GLH and the NHS Trusts that order through it. Each RIE joins
it in the same way as it joins another RIE: through a bridge, here the RIE's
[Messaging Gateway](#4-messaging-gateway-one-way-to-reach-every-external-api) to GOMS. To the routing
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
| Routing table | The RIE's routing rules (Content-Based Router) |
| Routers telling each other which networks they reach (a routing protocol) | RIEs sharing their Endpoint sets by [gossip](#14-gossip-every-engine-learns-every-route) |
| Router to router link | RIE to RIE: a [Messaging Bridge](#9-messaging-bridge-joining-two-integration-engines) |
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

#### 10. Event Message: notify, don't send the document

An [Event Message](https://www.enterpriseintegrationpatterns.com/patterns/messaging/EventMessage.html) gives "reliable, asynchronous event notification
between applications". A [Document Message](https://www.enterpriseintegrationpatterns.com/patterns/messaging/DocumentMessage.html) is different: it
transfers a data structure. For an event, what matters is when it happens, not what it carries. Many
events carry almost nothing, and their arrival alone tells the receiver to act.

In microservices terms this is a [Domain Event](https://microservices.io/patterns/data/domain-event.html):
something that has happened in the business domain, such as a patient being admitted or an order being
created, published for other systems to react to.

**What an event looks like here.** A Domain Event is the **event resource**: the `Encounter`,
`Patient` or `Task` the event is about. At rest in an API it is just that resource. When it is sent from
one system to another it gains **event metadata**, the HL7 v2 `MSH` segment or the FHIR
`MessageHeader`, which names the event, its sender and its time. For example:

- `MessageHeader` + `Encounter`, for patient encounter events (IHE PEM);
- `MessageHeader` + `Patient`, for patient identity events (IHE PAM and PIX).

Between a system's own internal components the metadata may be dropped, and the event is simply
written with `PUT`, `POST` or `PATCH`.

HL7 v2 ADT messaging is already event messaging, in its sent form. An `ADT^A01` (admit a patient) is `MSH`,
naming the trigger event, plus the `PID` and `PV1` segments: the patient and the encounter. Events like
these carry their own resource, so they don't need a shared record.

**Replacing document messages with events.** Patterns 1 to 9 move documents. The order (`OML_O21`) and
the report (`ORU_R01`) travel across the network, and each system along the way keeps its own copy.
Replacing these document messages with events is the next step. Once orders and reports are held where
every system can read them, the Order Placer and the Order Filler only need to tell each other what has
happened.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-event-message.svg" alt="Event Message: the Order Placer and Order Filler notify each other of events"/>
<br clear="all"/>
<p class="figureTitle">Event Message: the Order Placer and Order Filler notify each other of events</p>

> **Note: replacing document messages needs a shared record.** This prerequisite is for replacing
> document messages, such as orders and reports, with events, not for events in general. Orders and
> reports are held once, where both parties can read them: in the regional shared care records, in the
> NHS England Single Patient Record (UGR and PDM) or in the regional FHIR Repository. 

- **Events, not documents.** The Order Placer writes the order to the shared record and sends **Order
  Created**. The Order Filler reads the order and replies **Order Accepted** or **Order Rejected**. When
  it has written the report to the shared record, it sends **Order Completed**, and the Order Placer
  reads the report from there. Each event is the `Task`, sent with a `MessageHeader`, naming the order
  and its new state, not its contents. The states are the `Task.status` values `requested`, `accepted`,
  `rejected` and `completed`.
- **A conversation.** The events about one order form a
  [conversation](https://www.enterpriseintegrationpatterns.com/patterns/conversation/index.html), "an exchange of related messages". The Order Placer
  subscribes to its order and is told of each change
  ([Subscribe-Notify](https://www.enterpriseintegrationpatterns.com/patterns/conversation/SubscribeNotify.html)). It doesn't have to keep asking
  ([Polling](https://www.enterpriseintegrationpatterns.com/patterns/conversation/Polling.html)), which is what NHS England GOMS needs today (Task polling,
  see the [Messaging Gateway](#4-messaging-gateway-one-way-to-reach-every-external-api)).
- **The RIE's part.** The RIE routes events with the same
  [Content-Based Router](#3-content-based-router-one-inbound-channel-many-destinations), and a
  [Message Dispatcher](#7-message-dispatcher-one-message-many-systems) can tell several parties at once.
  Once parties subscribe to the events they want (FHIR Subscription), the routing becomes a Dynamic
  Router: each subscription is a routing rule set by the receiver.
  Events are small, so a [Messaging Bridge](#9-messaging-bridge-joining-two-integration-engines) carries
  them just as easily. The network already sends one event: the order status update (`O51`) across the
  bridge.

Because the order and the report are held in one place, there are no copies to drift out of step when a
report is amended. A new party, such as another shared care record, reads the record instead of needing a
feed of its own, and the network carries only what has changed.

#### 11. Publish-Subscribe Channel: every subscriber gets the event

A [Publish-Subscribe Channel](https://www.enterpriseintegrationpatterns.com/patterns/messaging/PublishSubscribeChannel.html) delivers each event to every receiver that has asked for it. The
publisher sends the event once and doesn't need to know who the subscribers are.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-publish-subscribe.svg" alt="Publish-Subscribe Channel: one event, every subscriber"/>
<br clear="all"/>
<p class="figureTitle">Publish-Subscribe Channel: one event, every subscriber</p>

[FHIR Subscription](https://hl7.org/fhir/uv/subscriptions-backport/) is an example. A subscriber
registers its interest with a FHIR server, as a topic or as search criteria, and is notified when a
matching resource changes. It can enhance the
[Message Dispatcher](#7-message-dispatcher-one-message-many-systems): instead of the RIE holding a fixed
list of recipients, each system subscribes to the events it needs, and adding a recipient is a new
subscription, not a change to the dispatcher.

Adding FHIR Subscription changes the RIE's routing as well as its delivery. Each subscription is a rule
set by the receiver, which makes the [Content-Based Router](#3-content-based-router-one-inbound-channel-many-destinations) a
[Dynamic Router](https://www.enterpriseintegrationpatterns.com/patterns/messaging/DynamicRouter.html).
Strictly, a subscription with filter criteria (for example only orders for its own ODS code) is a
Recipient List worked out from the subscriptions; a pure Publish-Subscribe Channel sends every event on
the topic to every subscriber, and each subscriber ignores what it doesn't need.

NHS England's Multicast Notification Service is a national Publish-Subscribe Channel. The
[MNS use case](#mns-push-the-notification-pull-the-data) describes how to adopt it with NHS England's
FHIR APIs, such as PDS, to form Domain Events.

#### 12. Wire Tap: an audit record of every exchange

A [Wire Tap](https://www.enterpriseintegrationpatterns.com/patterns/messaging/WireTap.html) inspects the
messages on a channel without changing them. It is a simple
[Recipient List](https://www.enterpriseintegrationpatterns.com/patterns/messaging/RecipientList.html) on the
channel: each message carries on along the main channel, and a copy goes to a second channel.

The RIE uses a Wire Tap to populate the **Audit Record Repository**. Every message exchange and every API
query that passes the RIE is tapped. The copy goes to an audit creator, which records the exchange as a
FHIR `AuditEvent`, following [IHE Basic Audit Log Patterns (BALP)](https://profiles.ihe.net/ITI/BALP/volume-1.html),
and sends it to the Audit Record Repository with IHE Record Audit Event [ITI-20]. The original exchange
carries on to its destination unchanged.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-wiretap-audit.svg" alt="Wire Tap: every message exchange and API query recorded in the Audit Record Repository"/>
<br clear="all"/>
<p class="figureTitle">Wire Tap: every message exchange and API query recorded in the Audit Record Repository</p>

| What is tapped | Where | What the audit record says |
|---|---|---|
| Message exchanges: orders, reports, status updates and events (HL7 v2 and FHIR Messages) | The Order Switch and Results Switch, the [Messaging Bridge](#9-messaging-bridge-joining-two-integration-engines) and the [Messaging Gateway](#4-messaging-gateway-one-way-to-reach-every-external-api) (for example to NHS England GOMS) | Who sent it, who received it, when, the message type (for example `OML_O21`, `ORU_R01`) and the patient it concerns |
| API queries: FHIR RESTful reads and searches | The RIE's FHIR server and the regional FHIR APIs in front of the FHIR Repository | Which client (and user, where known) asked, when, what was asked for, and the patient it concerns |
{:.grid}

Audit consumers, such as information governance, search the repository with IHE Retrieve ATNA Audit
Event [ITI-81] (`GET /AuditEvent`). They can answer the questions that matter for accountability: who sent
which patient's order or report, to whom, and when; and who looked at which patient's data. 

The clinical content itself reaches the
[FHIR Repository](#5-message-enrichment-narrative-and-structured-results-in-one-report) and the
shared care records through the
[Message Dispatcher](#7-message-dispatcher-one-message-many-systems). The Wire Tap records only that the
exchange happened.

**Beyond the RIE.** At present only the RIE taps its exchanges this way. The same approach could extend to
the other systems in the [system of systems](#8-system-of-systems-systems-built-from-systems):

- **NHS Trust TIEs** could tap the orders and reports they exchange with the RIE, and with their own EPR and
  EDMS.
- **Regional shared care records** built on IHE XDS already audit their transactions with
  [IHE ATNA](https://profiles.ihe.net/ITI/TF/Volume1/ch-9.html), which records each one with the same
  Record Audit Event [ITI-20].

If each system records to the same Audit Record Repository, or to repositories that can be searched
together, one patient's order or report could be followed from end to end: from the Trust, through the
RIE, to the laboratory and the shared care record.

#### 13. Message Filter: only what each recipient should receive

A [Message Filter](https://www.enterpriseintegrationpatterns.com/patterns/messaging/Filter.html) passes on only the messages a recipient should receive, and drops the rest.
It doesn't change the messages it passes.

In diagnostics, a filter is often an information governance or clinical safety decision, not just a
question of what a system can accept. For example, NW Genomics shares only cancer reports with the
Greater Manchester Care Record (GMCR). This stops clinicians from inadvertently revealing a genomic
condition to a patient prematurely, before the clinician who ordered the test has discussed the result
with them.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-filter.svg" alt="Message Filter: only cancer reports for patients in the GMCR catchment"/>
<br clear="all"/>
<p class="figureTitle">Message Filter: only cancer reports for patients in the GMCR catchment</p>

The GMCR feed uses two filters. The patient must be in the GMCR catchment (a Greater Manchester
postcode, or a GP practice registered with GMCR), and the report must carry a cancer test code. 

With NHS England services, filters are often used to elaborate a smaller use case before general
adoption:

- **[Single Patient Record (UGR)](#single-patient-record-ugr):** only the report types the UGR takes,
  ctDNA reports at first.
- **[NHS England Pathology API](#nhs-england-pathology-api):** only discrete results, for tests
  requested by general practice.

Widening the use case then means changing the filter, not the interface.

A filter applied on an API is often used to implement role-based access restrictions. For example, it
stops administrative staff from accessing clinical records: the same query returns the clinical
resources to a clinician and leaves them out for an administrator, based on the role in the caller's
access token. 

Because filter rules decide who sees a patient's results, they should be agreed with the clinical
safety and information governance leads, and changed with the same care.

#### 14. Gossip: every engine learns every route

In a network of RIEs, each engine knows the destinations it delivers to: its NHS Trusts, its laboratory
LIMS, the regional shared care records, and its bridges to other regions. Each region changes these in its
own engine, on its own servers, and there is no central register of them. Yet every engine, and every
network map, needs to know what the others reach, and whether it's running.

A [gossip protocol](https://en.wikipedia.org/wiki/Gossip_protocol) spreads that knowledge with no central
register. It comes from distributed systems, where it keeps the servers of databases such as
[Amazon's Dynamo](https://www.allthingsdistributed.com/files/amazon-dynamo-sosp2007.pdf) and
[Apache Cassandra](https://cassandra.apache.org/doc/latest/cassandra/architecture/dynamo.html) in step:

- **One author for each entry.** Each RIE is the only author of its own region's destinations, held as
  FHIR `Endpoint`s, which it publishes as one **Endpoint set** with a version number that only goes up.
- **Digests, then data.** Every few minutes each RIE asks each of its peers (the RIEs it has a Messaging
  Bridge to) for a digest: which sets it holds, and the version of each. It then fetches only the sets that
  are newer than its own copies.
- **Passed on.** A peer serves every set it holds, not only its own. So a change spreads from engine to
  engine, and reaches engines with no bridge to the region that made it.
- **Signed.** Each set is signed by the engine that made it, so an engine passing it on can't change it.
- **A heartbeat.** Each engine reconfirms its set every round, changed or not. A set that hasn't been
  confirmed for a day is flagged: its engine, or every route to it, may be down.

```mermaid
sequenceDiagram
    participant NEY as NE&Y RIE
    participant NW as North West RIE
    participant NHSE as NHS England directory<br/>(North Thames, GOMS)

    NW ->> NHSE: Which Endpoints do North Thames's<br/>organisations have? (mCSD ITI-90)
    NHSE -->> NW: GOSH, ... (searchset)
    Note over NW: Makes North Thames's set, signs it
    NEY ->> NW: Which sets do you hold? ($gossip)
    NW -->> NEY: North West v42, NE&Y v17, North Thames v5
    NEY ->> NW: North Thames's set, please ($gossip?network=69A70)
    NW -->> NEY: North Thames's set, signed by the North West
    Note over NEY: Checks the signature, stores it:<br/>now knows GOSH is on North Thames's line
```

It is by **pull**: an engine only reads its peers, and never writes into another engine. Each read is plain
FHIR on the bridge that already carries orders and reports: the system operation `$gossip`, and an
[IHE mCSD](https://profiles.ihe.net/ITI/mCSD/volume-1.html) `Endpoint` search (ITI-90). A national service
that doesn't run an RIE, such as NHS England's directory for London North Thames GLH, only has to answer
the search: one RIE reads it, makes and signs that region's set, and gossip passes it on. See the NW Genomics
FHIR IG's [Endpoint Gossip](EndpointGossip.html) page.

Three everyday questions show it working:

| Question | What happens |
|---|---|
| Which line serves this station? London North Thames GLH has no RIE: its Trusts order through NHS England's Genomic Order Management Service (GOMS). We think Great Ormond Street Hospital (GOSH) is one of them, but today that's only in our own hand-written copy of North Thames's details | One RIE reads North Thames's Endpoints from NHS England (its directory, Care Directory Services, or GOMS serving `$gossip`), makes North Thames's set and signs it, and gossip passes it to every RIE. Every engine then knows for certain which organisations North Thames serves, and learns within a round when that changes |
| A new station is served: a Trust in NE&Y starts receiving reports | NE&Y's RIE adds it to its set, which goes up a version. Within a round or two, the North West RIE holds the new set and its network map shows the Trust, reached over the bridge |
| A train no longer stops: a LIMS is taken offline for an upgrade | Its RIE suspends the connection; its next set says so, and every engine's map shows the LIMS as suspended, with its queue, rather than anyone finding out when results fail to arrive |
{:.grid}

Gossip changes what each engine **knows**, not where it **sends**. Each engine's
[Content-Based Router](#3-content-based-router-one-inbound-channel-many-destinations) still routes from
reviewed rules: a set received from another region never redirects patient messages. It lets each region
see the others as they are now, and is the first step towards routing rules that each engine keeps in step
with its partners.

> **Railway analogy:** [Diagnostic 'Rail' Network: A new station, or a train that no longer stops](DiagnosticRailNetwork.html#a-new-station-or-a-train-that-no-longer-stops) · **Design:** Test Directory, Annex A: sharing Endpoints between RIEs (gossip)

### Use cases

#### dWGS: decentralised whole genome sequencing

NHS England is moving whole genome sequencing for rare and inherited disease from one central laboratory
to a distributed model (dWGS). The Requesting Genomic Laboratory (RGL) sends the samples and a national
digital manifest to the Sequencing Genomic Laboratory (SGL), which may be in another region. For NE&Y
patients, Leeds GLH is the RGL and NW Genomics is the SGL.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-uc-dwgs.svg" alt="dWGS use case"/>
<br clear="all"/>
<p class="figureTitle">dWGS use case</p>

1. Leeds GLH sends the digital manifest, a CSV file defined by the NHS England RGL to SGL SOP v1.0, to the
   NW RIE.
2. A [Message Translator](#2-message-translator-any-format-in-the-regional-standard-out) converts each
   row into the canonical order, a FHIR Message `O21`.
3. A [Content-Based Router](#3-content-based-router-one-inbound-channel-many-destinations) sends it to the SGL as a
   sub-order (`LAB-35`).
4. A second Message Translator converts it to HL7 v2 for the SGL's LIMS: first to the NW canonical
   `OML^O21`, then to the `ORM^O01` that the NW Genomics LIMS takes. Here it is the Secondary LIMS,
   doing work sub-contracted by Leeds.

Leeds doesn't need an interface to the NW Genomics LIMS, and that LIMS doesn't need to read the national manifest. 

Ideally, the first Translator would run in the NE&Y region, in the NE&Y RIE at Leeds GLH. This could
also be a micro RIE, like the [integration adaptor](#integration-adaptor-a-micro-rie). The sub-order would
then cross the [Messaging Bridge](#9-messaging-bridge-joining-two-integration-engines) as a FHIR Message,
the canonical model, and each region would translate only its own formats. The diagram above shows the
NW RIE doing both translations; the one below shows the first translation in the NE&Y region.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-uc-dwgs-ney.svg" alt="dWGS with the first Translator in the NE&Y region"/>
<br clear="all"/>
<p class="figureTitle">dWGS with the first Translator in the NE&Y region</p>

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

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-uc-goms.svg" alt="GOMS use case"/>
<br clear="all"/>
<p class="figureTitle">GOMS use case</p>

1. Trusts with order comms send each order (`LAB-1`) from the EPR, through their TIE, to the Order
   Switch.
2. For orders entered in GOMS, the RIE's
   [Messaging Gateway](#4-messaging-gateway-one-way-to-reach-every-external-api) polls GOMS for new
   `Task`s (`GET /Task`), retrieves each order and converts it to HL7 v2. From then on it is handled like
   any other order.
3. The Order Switch sends every order to the Primary LIMS.
4. The Primary LIMS sends its sub-orders back through the RIE. The Router sends each one to a Secondary LIMS, to
   another region over a Messaging Bridge or, in future, through GOMS to another GLH.

To the Primary LIMS, an order from GOMS looks the same as one from a Trust EPR, so adding GOMS needs no change to
the LIMS. Polling could later be replaced by NHS England's
MNS Genomic Order Event, an
[Event Message](#10-event-message-notify-dont-send-the-document). At present, orders taken from GOMS are
for the proband only. 

#### Single Patient Record (UGR)

Logically, the NHS England Single Patient Record (UGR), the Unified Genomic Record, is another shared
care record system. The RIE
sends it reports in the same way it sends them to the regional
shared care records. This is planned; there is no integration with the Single Patient Record (UGR) yet. Both phases start the same way:

1. The NW Genomics LIMS (the Primary LIMS and the Secondary LIMS) send each final report (`ORU_R01`) to the RIE.
   Its [Message Dispatcher](#7-message-dispatcher-one-message-many-systems) sends the report to the
   regional shared care records, as a document (a `DocumentReference` with the PDF, the content of an
   IHE ITI-105), and to the Single Patient Record (UGR) route.
2. A [Message Filter](https://www.enterpriseintegrationpatterns.com/patterns/messaging/Filter.html) passes on only the report types the Single Patient Record (UGR) takes: ctDNA reports at
   first.

**Phase 1: the PDF.**

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-uc-ugr-phase1.svg" alt="Single Patient Record (UGR) phase 1: the PDF"/>
<br clear="all"/>
<p class="figureTitle">Single Patient Record (UGR) phase 1: the PDF</p>

3. A [Messaging Gateway](#4-messaging-gateway-one-way-to-reach-every-external-api) sends the PDF to the
   Single Patient Record (UGR), using NHS England's custom FHIR interaction (a `DiagnosticReport` with the PDF attached).
4. The Single Patient Record (UGR), through an interaction like ITI-105, registers a pointer to the report with the National
   Record Locator (NRL) and stores a copy of the PDF in a national document repository.

**Phase 2: a FHIR Document.**

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-uc-ugr-phase2.svg" alt="Single Patient Record (UGR) phase 2: the FHIR Document"/>
<br clear="all"/>
<p class="figureTitle">Single Patient Record (UGR) phase 2: the FHIR Document</p>

3. From the same filter, a
   [Content Enricher](#5-message-enrichment-narrative-and-structured-results-in-one-report) adds the
   structured results held in the FHIR Repository, such as reportable variants, and builds a FHIR
   Document.
4. A Messaging Gateway sends the FHIR Document to the Single Patient Record (UGR), again by a custom FHIR interaction.
5. The Single Patient Record (UGR) persists it in the Patient Data Manager (PDM).

Because the report is the one the regional shared care records already get, the Single Patient Record (UGR) adds a filter, an
enricher and a gateway to the RIE, not a new feed from each LIMS. Widening either phase to more report
types means changing the filter. 

> **Railway analogy:** [Diagnostic 'Rail' Network: Depots and yards: where the UGR fits](DiagnosticRailNetwork.html#depots-and-yards-where-the-ugr-fits)

#### MNS: push the notification, pull the data

The NHS England Multicast Notification Service (MNS) builds on
[Event Message](#10-event-message-notify-dont-send-the-document). GOMS and the Single Patient Record (UGR), the two use cases
above, share orders and reports as data and documents, through FHIR RESTful APIs. They provide the
shared record that Event Messages need. MNS adds the notification. Used together, MNS **pushes** a
notification and the receiver **pulls** the event and the data from GOMS or the Single Patient Record (UGR). Nothing large crosses the network until someone
needs it.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-uc-mns.svg" alt="MNS use case"/>
<br clear="all"/>
<p class="figureTitle">MNS use case</p>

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
and carries only a reference to the changed resource, so every notification is followed by a pull. 

The same approach works with NHS England's other FHIR APIs. MNS also publishes patient events from the
Personal Demographics Service (PDS), for example a change of GP or a death. The receiver retrieves the
`Patient` from the PDS FHIR API: the Domain Event is the `Patient`. Sent on to another system with the
event metadata, it is `MessageHeader` + `Patient`, the same shape as an IHE PAM patient event (see
[Event Message](#10-event-message-notify-dont-send-the-document)).

#### NHS England Pathology API

NHS England's
[Pathology and Laboratory Medicine Reporting FHIR API](https://digital.nhs.uk/developer/api-catalogue/pathology-laboratory-reporting)
sends structured pathology test results to the general practice that requested the test. It will replace
the Pathology Messaging EDIFACT API, and is in private beta, with onboarding by invite. It uses the same
push and pull as [MNS](#mns-push-the-notification-pull-the-data): the results are stored in the Patient
Data Manager (PDM), MNS tells the GP system, and the GP system pulls them.

The API takes discrete results, not reports, and may only be for results to general practice. So, as
for the [Single Patient Record (UGR)](#single-patient-record-ugr), a
[Message Filter](https://www.enterpriseintegrationpatterns.com/patterns/messaging/Filter.html) decides
what goes to it.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-uc-pathology-api.svg" alt="NHS England Pathology API use case"/>
<br clear="all"/>
<p class="figureTitle">NHS England Pathology API use case</p>

> **Note: who is the "laboratory middleware"?** NHS England's diagram shows reports being sent by a
> "laboratory middleware system". In our terms that role is a
> [Messaging Gateway](#4-messaging-gateway-one-way-to-reach-every-external-api): the component that
> reaches an external API. In practice, for an NHS Trust or a regional diagnostic service, it is usually
> the order comms software, which created the order and gets the report back from the LIMS. The actual
> laboratory middleware is the RIE described in this chapter, which sits between the LIMS and every other
> system. 

Sending the results (the numbered steps):

1. The LIMS sends its results (`ORU_R01`) to the
   [integration adaptor](#integration-adaptor-a-micro-rie). A Message Filter passes on only discrete results
   for tests requested by general practice. The Messaging Gateway converts them to a FHIR document
   `Bundle`, one patient and one `DiagnosticReport` each, following the NHS England Pathology FHIR
   Implementation Guide on UK Core, and sends it to the Pathology API.
2. The Pathology API stores the results in PDM.
3. It publishes a test report stored event to MNS.
4. MNS delivers the event to the requesting practice's GP system.
5. The GP system retrieves the results from PDM.

The acknowledgement comes back (the lettered steps):

- **a.** The GP system stores an acknowledgement in PDM, saying whether it processed the results.
- **b.** PDM publishes an acknowledgement event to MNS.
- **c.** MNS delivers the event to the adaptor's Messaging Gateway.
- **d and e.** The gateway retrieves the acknowledgement through the Pathology API, which reads it from
  PDM.

PDM is also where the [Single Patient Record (UGR)](#single-patient-record-ugr) keeps its phase 2 FHIR
Documents, so the same national store serves both. For the RIE it is one more filter and gateway: the
LIMS sends its results once, as it already does, and the gateway adds the NHS England interaction.

#### Integration adaptor: a micro RIE

The integration adaptor is a micro version of the RIE for NHS Trusts. It does two jobs the Trust's own
systems can't: it translates the Trust's HL7 v2 to and from FHIR, and it handles the
[MNS](#mns-push-the-notification-pull-the-data) pattern, taking the notification and pulling the event
and the data. The Trust's EPR, EDMS and TIE carry on with HL7 v2.

In Domain Driven Design terms the adaptor is the Trust's
[Anti-Corruption Layer](#2-message-translator-any-format-in-the-regional-standard-out): the Trust's
systems keep their own model, and the adaptor alone translates between it and the network's.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-uc-trust.svg" alt="Integration adaptor use case"/>
<br clear="all"/>
<p class="figureTitle">Integration adaptor use case</p>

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
| Deliver to the right Trust, LIMS or GLH | Content-Based Router driven by rules held as FHIR `Endpoint`s and `ValueSet`s, not new interfaces; a Recipient List where one report goes to several places |
| Use NHS England GOMS, FHIR repositories, IHE XDS | Messaging Gateway, so the choice is configuration |
| Deliver outside the region | Forward to a partner RIE over a Messaging Bridge, using routing rules |
| Reports with narrative and structured results | Message enrichment: stored results from the FHIR Repository added to the attested report as it passes the Results Switch |
| Standards compliance (NHS, EU, international) | Canonical Data Model: the NW Genomics FHIR IG |
| Placer and Filler kept in step without copying documents | Event Messages (Order Created, Accepted, Rejected, Completed), once orders and reports are held in a shared record |
| Accountability: who sent, received or viewed which patient's data | Wire Tap on every message exchange and API query, recorded as IHE BALP `AuditEvent`s in the Audit Record Repository |
| Each recipient gets only what it should (information governance, clinical safety) | Message Filter, for example only cancer reports for patients in the GMCR catchment |
| Every engine knows what the others reach, with no central register | Gossip: each RIE publishes its own signed Endpoint set, and every RIE pulls and passes on newer sets |
| Low cost of adoption for Trusts | Runs on Health Connect, on site or in the cloud |
{:.grid}

The RIE gives North West Genomics, and potentially other GMSAs and NHS Trusts, one NHS owned,
standards based route for genomic orders and reports. It already works with today's HL7 v2
systems, and it is ready for NHS England's national genomic services.

### Worked examples

Notebooks that work through this chapter's ideas, shown with their saved outputs:

- [Notebook 04: Converting an HL7 v2 ORU_R01 laboratory report into a FHIR Message](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/notebooks/04-laboratory-report-fhir-from-hl7v2.html)
- [Notebook 09: Genomic Order Management Service: FHIR to HL7 v2 for a LIMS](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/notebooks/09-genomic-order-management-fhir-to-hl7v2-for-lims.html)
- [Pathology notebook 01: Converting NHS England's HL7 v2 ORU_R01 pathology examples into FHIR Messages](https://github.com/KevinMayfield/PathologyAndLaboratory/blob/main/notebooks/01-oru-r01-to-fhir-message.ipynb), from the [Pathology and Laboratory guide](https://kevinmayfield.github.io/PathologyAndLaboratory/): the same approach as notebook 04, for pathology
