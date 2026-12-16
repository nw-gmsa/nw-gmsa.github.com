<div class="alert alert-danger" role="alert">
This page is a work in progress. It is being restructured, and sections marked <i>To write</i> are
still to be written.
</div>

<div class="alert alert-info" role="alert">
This page is published from Chapter 3: Informatics Models of the Diagnostics Interoperability Handbook.
Edit the handbook, not this page.
</div>

The same diagnostic data is described by two kinds of model. **Informatics models** describe what the
information means: the clinical record, its documents and the concepts inside them. **Implementation
models** describe how systems carry and store it: messages, resources and APIs. Both are needed, and
they answer different questions.

Analytics uses a third set of models again: registries, data platforms and research databases such as
OMOP, built from copies of the operational data. 

### 1. Why the link is hard

*To write: the link between health informatics and implementation is a difficult subject. The same data
is described three ways: by health informatics (archetypes, templates, compositions), by software design
(Domain Driven Design) and by implementation (messages, resources, APIs). In large systems, Domain Driven
Design tends to be the hidden bridge between the other two.*

Much of the confusion described in
*different groups, different languages* (Diagnostics Interoperability Handbook)
comes from treating one kind as the other: a clinical document model applied to workflow, or an
exchange format used as the clinical model.

| | Informatics models | Implementation models |
|---|---|---|
| **Question answered** | What does the information mean, and how is it structured in the clinical record? | How do systems exchange, store and query it? |
| **Typical artefacts** | Compositions, archetypes and templates | FHIR profiles, HL7 v2 segments and conformance profiles, FHIR Questionnaires, API definitions, the canonical data model |
| **Who works with them** | Clinical informaticians, clinicians, business analysts (BAs) and project staff | Integration engineers, software and data engineers, system suppliers |
| **Standards bodies** | PRSB, openEHR, ISO 13606, Xt-EHR | HL7 (FHIR, v2), IHE |
| **Where it is tested** | Clinical review and sign-off | Conformance testing and Connectathons |
{:.grid}

#### A ubiquitous language problem

In Domain Driven Design, a **ubiquitous language** is the one vocabulary a team shares, so that a word
means the same thing to everyone who uses it. Across health informatics and implementation we don't have
one. The same three words, template, archetype and composition, mean something different to each group:

<img style="float:none;display:block;max-width:100%;padding:3px;" src="informatics-terminology.svg" alt="Template, archetype and composition: what each word means to each group"/>
<br clear="all"/>
<p class="figureTitle">Template, archetype and composition: what each word means to each group</p>

- **Health informatics.** An archetype is one clinical concept: an openEHR Archetype, or in FHIR a
  Profile on a resource. A template constrains archetypes for one use, such as an order entry form: an
  openEHR Template or a FHIR Questionnaire. A composition is the record as a document: an openEHR
  Composition, or a FHIR Document, which includes a `Composition` resource. The colours in this
  chapter's diagrams use these meanings.
- **EU / EHDS (Electronic Health Record sharing).** For the European Health Data Space, which is about
  sharing Electronic Health Records, the archetype-level models are **EU Core** (HL7
  Europe Core) and the EHDS data sets. The compositions are the EHDS priority reports: the **EU Laboratory
  Report**, **Imaging Report** and **Hospital Discharge Report**, each a FHIR Document. EHDS defines no
  templates for data capture. 
- **Database (Electronic Health Record).** Archetype-level data usually ends up as SQL tables. openEHR is also a database standard:
  an openEHR repository (CDR) stores Compositions built from archetypes, queried by archetype path with
  AQL. In openEHR the template is also a persistence option: data can be stored by template, as well
  as by archetype.
- **Business analysts.** BAs and project staff describe both templates and compositions as
  spreadsheets of data items, or as logical models.
- **Domain Driven Design.** Inside one system, data entry produces an aggregate. Entities, value objects
  and the domain events that record each change sit at the level of an archetype. A composition is an
  aggregate again, seen as a read model.
- **DDD (integration).** Between systems, which DDD calls bounded contexts, a completed template is sent
  as a command, in a **Published Language** that both sides translate to: HL7 v2, FHIR and IHE XDS are
  all published languages. Changes travel as domain events. Compositions become **CQRS** read models,
  kept in a repository and queried through an **Open Host Service**, such as a FHIR API. The translation
  at each boundary is an **Anti-Corruption Layer**, which stops one system's model leaking into
  another's: in this handbook, the RIE's
  [Message Translator](exchange.html#2-message-translator-any-format-in-the-regional-standard-out)
  and the [integration adaptor](exchange.html#integration-adaptor-a-micro-rie).
- **HL7 v2.** The template is the message, such as `OML_O21`, and an archetype is a segment, such as
  `PID`, `SPM` or `OBX`. HL7 v2 has no composition; the nearest is a document message, such as
  `ORU_R01`, carrying the report.
- **IHE XDS / MHD.** Document sharing has no template. The archetype-level item is the document's
  metadata: the Document Entry in XDS, or the `DocumentReference` in MHD. The composition is the
  document itself, often CDA or a FHIR Document. For imaging, DICOM objects may also sit at the level of
  an archetype; this is still to confirm.
- **FHIR implementation.** In exchanged and stored data, the template is a `Questionnaire` with its
  `QuestionnaireResponse`, an archetype is a resource, and a composition is a FHIR Document. This is
  FHIR in use, as distinct from FHIR used to define models, such as FHIR Profiles, which belong with
  health informatics.

So when two groups say "template", "archetype" or "composition", they may not mean the same thing. It is
worth agreeing which meaning is in use before the conversation goes further.

### 2. Health informatics models: archetype, template, composition

*To write: health informatics generally splits models into archetypes, templates and compositions.*

#### Archetypes

An **archetype** is a reusable definition of one clinical concept, such as a laboratory test result, a
specimen or a TNM stage. It is deliberately maximal: it includes everything that might be recorded about
the concept, anywhere. International archetypes are agreed by clinicians in the
[openEHR Clinical Knowledge Manager](https://ckm.openehr.org/ckm/) (CKM). ISO 13606 uses archetypes in
the same way.

#### Templates

A **template** combines and constrains archetypes for one use: a genomic test request form, a
histopathology synoptic report or an MDT outcome. It removes what isn't needed, sets cardinality and
binds the remaining elements to terminology (SNOMED CT, LOINC). The same archetype is reused by many
templates, so a specimen means the same thing on a request form and in a report.

*To write: templates are mostly about data capture, such as an order entry form.*
 How archetypes and templates fit a
national standards chain is described in
*a standards delivery chain* (Diagnostics Interoperability Handbook).

#### Compositions: the record as documents

Clinical informatics sees the patient record as a set of **compositions**: documents, each with a
context (who, when, where) and sections under agreed clinical headings. A discharge summary, a
pathology report and a genomic test report are each a composition. openEHR has a `COMPOSITION` class,
HL7 CDA is a composition, and in FHIR it is the `Composition` resource at the head of a FHIR Document.
PRSB defines the headings for the English NHS.

This is why, to clinical informatics, FHIR often *is* the FHIR Document. Diagnostic workflow doesn't
naturally produce one: the `Composition` can only be assembled at the end, from the orders and results
that travelled the network. 

#### How the three fit together

<img style="float:none;display:block;max-width:100%;padding:3px;" src="informatics-models.svg" alt="Template, archetypes and composition: the template reads and writes archetypes, the composition is built from them"/>
<br clear="all"/>
<p class="figureTitle">Template, archetypes and composition: the template reads and writes archetypes, the composition is built from them</p>

*The archetypes are the record, one clinical concept each. A template **reads** existing data from them,
such as the patient's diagnosis, to pre-populate the form, and **writes** what is entered on the form back
to them, such as the test requested and the specimen. A composition is **built** from archetypes,
including ones no form wrote, such as the laboratory's results, each filling a section of the report.*

So the template is about capturing data, the composition about presenting it, and the archetypes are what
both share. A specimen entered on the request form is the same archetype that appears in the report.

### 3. Domain Driven Design: the hidden bridge

*To write: Domain Driven Design (DDD) has similar structures to health informatics. In large systems it
tends to be the hidden bridge between informatics and implementation. Its main patterns here are bounded
contexts, data contracts, aggregates, commands and domain events.*

#### Bounded Contexts

A [bounded context](https://martinfowler.com/bliki/BoundedContext.html) is the part of a large domain
within which one model, and one meaning for each word, holds. DDD doesn't try to model everything at
once. It **subdivides health into domains**, each with its own model, and joins them at their
boundaries. We don't try to boil the ocean.

Health standards already work this way:

- **IHE** splits health into domains, each with its own technical framework: IT Infrastructure (ITI),
  Pathology and Laboratory Medicine (PaLM), Radiology (RAD), Patient Care Coordination (PCC) and others.
  Within PaLM, each loop of the
  [Laboratory Testing Workflow](ProcessModels.html#bounded-contexts) is a bounded context of its own.
- **HL7 v2** follows the same splits, in chapters: patient administration (ADT), orders, observation
  reporting, master files, and medical records and documents (MDM).
- **Compositions** tend to follow them too: a laboratory report, an imaging report and a discharge summary
  are each composed for their own domain.

Health informatics itself is split the same way, into disciplines that are bounded contexts of their own,
each with its own models and standards:

| Discipline | Focus | Typical models and standards |
|---|---|---|
| **Clinical informatics** | The patient record, as clinicians use it | openEHR archetypes and compositions, PRSB headings, EU Hospital Discharge Report, EU Patient Summary |
| **Laboratory informatics** | The work of the laboratory: orders, specimens, results | LIMS, HL7 v2 and FHIR orders and results, IHE PaLM |
| **Bioinformatics** | Genomic data and its analysis | Sequence and variant files (for example VCF), analysis pipelines, GA4GH standards, FHIR Genomics Reporting, openEHR Genomics |
| **Imaging informatics** | Images and imaging reports | DICOM, PACS, IHE RAD |
| **Health data science** | Data for analytics, registries and research | OMOP, registries, data platforms |
{:.grid}

Laboratory informatics, bioinformatics and imaging informatics belong together as **diagnostic
informatics**. They share a common data model, for orders, specimens, results and reports, and a common
process model: orders go out and reports come back (see [Process Models](ProcessModels.html) and
the Diagnostics Interoperability Handbook). Clinical informatics sends the orders and receives the reports, and
health data science works from copies.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="informatics-groupings.svg" alt="Health informatics groupings as bounded contexts"/>
<br clear="all"/>
<p class="figureTitle">Health informatics groupings as bounded contexts</p>

The same fact can look different in each. 
Neither is wrong. Each is right within its own context, and the contexts are joined at their boundaries.

The terminology problem in [section 1](#a-ubiquitous-language-problem) is partly a bounded context
problem: each group's words are right within its own context, and the trouble starts at the boundaries.

#### Data Contracts

A **data contract** is an agreement, between the team that produces data and the teams that use it, on
what the data contains, what it means and how it may change. It comes more from DDD's use in data
engineering than from DDD itself, and it usually sits at the **boundary between bounded contexts**, where
one domain's data is handed to another. 

Alongside the data contract, on the same boundary, sits an **Open Host Service**: the protocol the
providing context offers to anyone who needs its data, such as a FHIR API or an HL7 v2 feed. The Open
Host Service says how the data is offered; the data contract says what it contains.

Clinical informatics is normally represented by the data stored in the EPR. Two examples show what a
data contract between it and a diagnostic context has to settle:

<img style="float:none;display:block;max-width:100%;padding:3px;" src="informatics-data-contracts.svg" alt="Where data contracts sit: on the boundary between bounded contexts"/>
<br clear="all"/>
<p class="figureTitle">Where data contracts sit: on the boundary between bounded contexts</p>

- **Example 1: a Diagnostic Implication and a Condition.** Bioinformatics records a **Diagnostic
  Implication**: what a variant implies for a condition, an `Observation` in FHIR Genomics Reporting, or
  its equivalent in openEHR Genomics.
  Clinical informatics records a **Condition** on the patient's problem list in the EPR. They are not the
  same thing: the implication is evidence, and the Condition is a clinical judgement. The contract between
  them is for bioinformatics to supply the implication coded in a terminology the EPR uses, such as
  SNOMED CT, with stable identifiers. When the clinician confirms the diagnosis, the EPR records the
  Condition and links it back to the implication as its evidence (`Condition.evidence`). Each side keeps
  its own model.
- **Example 2: DICOM and the imaging report.** Imaging informatics works in DICOM: the images, and
  measurements as DICOM structured reports. DICOM is the right standard inside imaging, but not for the
  EPR, which needs the report rather than the pixels. The contract to clinical informatics is the imaging
  report, as HL7 v2 (`ORU_R01`) or a FHIR `DiagnosticReport`, with the images by reference: a FHIR
  `ImagingStudy`, or IHE XDS-I, opened in the imaging viewer. So clinical informatics uses HL7 v2 or FHIR,
  and DICOM stays within imaging.

#### Aggregates

*To write: an aggregate is a consistency boundary. It is like a template on the write side (data
capture) and like a composition on the read side (a read model). Example: the Genomic Test Order,
assembled from many messages, below.*

**On the write side, a template breaks down into events.** The completed Order Entry Template is an
aggregate. When it is extracted (`$extract` in FHIR, or into an `OML_O21` in HL7 v2), each section
becomes the resource for something that has happened: the order placed (a command event), the specimen
collected and the clinical findings recorded (domain events).

<img style="float:none;display:block;max-width:100%;padding:3px;" src="informatics-template-to-events.svg" alt="Template to events: the order entry form broken down into events"/>
<br clear="all"/>
<p class="figureTitle">Template to events: the order entry form broken down into events</p>

**On the read side, events are assembled into a composition.** Over the pathway, the events recorded
for the order are assembled into the report's Composition, also an aggregate: each event's resource
fills a section.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="informatics-events-to-composition.svg" alt="Events to Composition: events assembled into the report"/>
<br clear="all"/>
<p class="figureTitle">Events to Composition: events assembled into the report</p>

*To write: link to the wagon versions of these two steps, in
*from the form to the wagons* (Diagnostics Interoperability Handbook) and
*assembling the document from the wagons* (Diagnostics Interoperability Handbook).*

##### Assembling the aggregate from many messages

Because of the [bounded context split](ProcessModels.html#bounded-contexts), no single message carries the whole
picture. We **assemble the aggregate from several HL7 v2 messages**, each
adding its part. The identifiers (NHS Number, Medical Record Number, Account
Number, Placer and Filler Order Numbers) hold the pieces together.

In Domain Driven Design terms, the FHIR repository holds the aggregate as a
**read model**: a projection assembled from the events (HL7 v2 messages) of
several bounded contexts. HL7 v2 messages carry the state itself, not just a
notification that something changed, so this is **event-carried state
transfer** (Fowler). The integration engine does it with two
Enterprise Integration Patterns (Hohpe and Woolf): a **Message Dispatcher** sends a copy of each
message to the repository without disturbing the flow, and an **Aggregator** combines related
messages, using the identifiers above as correlation identifiers. The
systems of record remain the LIMS and the Trust EPRs.

> **A note on terminology.** We use "aggregate" in its business sense: the
> genomic test request and everything attached to it. Strictly, in DDD
> (Evans; Vernon) an aggregate is a consistency boundary owned and changed
> by one bounded context. What the repository holds is a read model, or
> materialized view, of that business aggregate.

| Interaction | HL7 v2 | Adds to the aggregate (FHIR) |
| --- | --- | --- |
| **LAB-1** order | `OML_O21` `ORC` | The initial `ServiceRequest` |
| **LAB-4** work order, or ILW **LAB-35** sub-contracted order | `OML_O21` `ORC` | A child `ServiceRequest`, linked to its parent |
| **LAB-5** results | `ORU_R01` `OBR`, `OBX` | `DiagnosticReport` and `Observation`s, including the genomic content |
| **LAB-3** report | `ORU_R01` `OBR`, `OBX` (`ED`) | A `DiagnosticReport` for the hospital, today carrying a PDF, related to the LAB-5 child `DiagnosticReport` |
{:.grid}

```mermaid
flowchart LR
    L1["LAB-1<br/>ORC"] --> SR["ServiceRequest<br/>(order)"]
    L4["LAB-4 / ILW LAB-35<br/>ORC"] --> CSR["ServiceRequest<br/>(child order)"]
    L5["LAB-5<br/>OBR, OBX"] --> DR["DiagnosticReport<br/>+ Observations<br/>(genomic)"]
    L3["LAB-3<br/>OBR, OBX (PDF)"] --> REP["DiagnosticReport<br/>(report to hospital, PDF)"]
    CSR -- "based on" --> SR
    DR -- "based on" --> CSR
    REP -- "based on" --> SR
    REP -- "related to" --> DR
    subgraph AGG["Aggregate in the FHIR repository"]
        SR
        CSR
        DR
        REP
    end
```

**LAB-5 is where the genomic content enters the aggregate.** Either
[FHIR Genomics Reporting](https://build.fhir.org/ig/HL7/genomics-reporting/index.html)
or the [HL7 v2.5.1 Laboratory Results Interface (LRI)](http://www.hl7.org/implement/standards/product_brief.cfm?product_id=279)
is acceptable. They are broadly compatible with each other.

**LAB-3 closes the loop.** At present it carries a PDF of the genomic
laboratory report, as an `OBX` with value type `ED`. The LAB-3 report is
also a `DiagnosticReport` in the aggregate. It is based on the hospital's
order, and related to the child `DiagnosticReport` from LAB-5 whose results
it reports. If a hospital asks, we
can add structured genomic data from the LAB-5 interactions. The likely source
of those `OBX` segments is the FHIR repository, not the LIMS that produces
the PDF.

At this point we can also produce a **document**: the
[HL7 Europe Laboratory Report](https://hl7.eu/fhir/laboratory/) as a FHIR
Document (or its CDA equivalent). Here we have found an issue with FHIR
`Composition`. It is not present in any earlier interaction, so it has to be
created at the end. We have not yet explored how to do that. The main problem
is the human-readable requirement: a FHIR Document expects narrative (HTML)
together with the resources. What we have instead is structured data and a
decoupled PDF.

#### Commands

*To write: a command is an intent to change something, such as "place this order". *

#### Domain Events

*To write: a domain event is something that has happened, such as Order Created or Report Final,
published for other systems to react to. See
[Diagnostic Integration Patterns: Event Message](exchange.html#11-event-message-notify-dont-send-the-document).*

#### Mapping the three views

*To write: one table relating each health informatics model to its DDD object and its implementation.
The [terminology diagram](#a-ubiquitous-language-problem) gives the full set of groups.*

| Health informatics | Domain Driven Design | Implementation |
|---|---|---|
| Template (data capture) | Aggregate (data entry), producing a command | FHIR Questionnaire and QuestionnaireResponse, HL7 v2 message (`OML_O21`) |
| Archetype | Domain Event (including command events), Entity, Value Object | The resource or segment: with a `MessageHeader` between systems (FHIR Message, HL7 v2 ADT, MNS), as `PUT`, `POST` or `PATCH` between internal systems |
| Composition (read) | Aggregate, as a read model | FHIR Document, the nearest in HL7 v2 being a document message (`ORU_R01`) |
{:.grid}

### 4. Implementation models

*To write: shorten to a pointer to the chapters that cover implementation in detail.*

| Implementation model | What it fixes | Where it is covered |
|---|---|---|
| HL7 v2 segments (`PID`, `PV1`, `ORC`, `OBR`, `OBX`, `SPM`) and FHIR resources | What each message carries | *the wagons* (Diagnostics Interoperability Handbook) |
| The canonical data model, built on EU Core and the EU Laboratory Report | One definition per data item, applied to HL7 v2 and FHIR | the Diagnostics Interoperability Handbook, [Diagnostic Integration Patterns, pattern 6](exchange.html#6-canonical-data-model-the-reason-the-other-patterns-stay-simple) |
| FHIR profiles and HL7 v2 conformance profiles | The data contract between systems | *the data contract* (Diagnostics Interoperability Handbook) |
| FHIR Questionnaires | The order entry form, `$populate` and `$extract` | the Diagnostics Interoperability Handbook |
| Messages, events and APIs (IHE LTW, FHIR Messaging, the EU Health Data API) | How the data moves | [Process Models](ProcessModels.html), the Diagnostics Interoperability Handbook, [Diagnostic Integration Patterns](exchange.html) |
{:.grid}

### 5. From document messaging to Domain Events and Resource APIs

*To write: at the implementation level we favour Domain Events for sending data between systems.
For practical and historic reasons we often use document messaging instead (`OML_O21` and `ORU_R01`).
With FHIR RESTful, resource based APIs, the messaging can become event based and the data retrieved
through the resource API: Domain Event = Resource. See
[Diagnostic Integration Patterns: REST API](exchange.html#10-rest-api-share-persisted-data-as-resources) and
[Event Message](exchange.html#11-event-message-notify-dont-send-the-document).*

The three models below reflect an evolving architecture. In practical terms it moved from HL7 v2
messaging, to HL7 v2 plus IHE XDS document sharing, to FHIR Workflow events, IHE MHD and FHIR Query
APIs. A real system will include all three.

The diagrams are coloured by health informatics model: **templates** in blue, **archetypes** in green
and **compositions** in purple. Command and domain events are archetypes. The databases follow the same
colours: EPR and LIMS databases tend to persist archetypes, and shared care record databases tend to
persist compositions.

**Why health standards have evolved this way.** Domain Driven Design gives each step a name, by the role
it plays between systems rather than by its technology:

| Model | Standard | Nearest DDD name | Why |
|---|---|---|---|
| Messaging | **HL7 v2** (ADT, `OML_O21`, `ORU_R01`) | **Domain Events** between bounded contexts, in a **Published Language** | A published language is a shared, documented format that two systems both translate to, which is what an agreed HL7 v2 standard is. ADT messages are domain events. An `ORU_R01` that carries the whole report is event-carried state transfer, rather than a pure event. |
| Messaging and document repository | **IHE XDS / MHD** | A **Repository** of aggregates (the documents), in its own bounded context (the shared care record) | A DDD repository finds and stores whole aggregates by identity or criteria; a document registry and repository does this for compositions. A registry that others query is also a read model. |
| API and event | **FHIR RESTful API** | **Open Host Service** in a **Published Language** | An open host service is a protocol anyone can use to reach a system. FHIR resources are the language it speaks. Used only for reads, it is the query side of CQRS. |
| API and event | **Database** behind the API | **Repository**; **CQRS** and **Event Sourcing** | CQRS separates the write model, fed by commands, from the read models. That is the API and event model: each system stores data in any format, and the FHIR Query API is the read side. Compositions are read models. Event Sourcing would keep the domain events themselves as the record. |
{:.grid}

Read this way, the evolution follows the DDD toolkit: from events carrying whole documents between
systems, to repositories of compositions, to open host services on the read side of CQRS. Not all of
these terms are from Evans' original book: domain events were added to DDD later, and CQRS and Event
Sourcing grew up alongside it. They are widely treated as part of the DDD toolkit.

#### A delivery path

Looking back, the work fell into three stages, each building on the one
before and none needing the Trusts to change first:

1. **Align the model with the EU Laboratory Report, plus workflow.** From the early stages the canonical model followed HL7 Europe Core and the EU Laboratory Report for its semantics. What we added was the workflow modelling those models leave out: the IHE LTW loops and the identifiers that close them ([above](ProcessModels.html#several-closed-related-loops)). That model was carried in HL7 v2, because that is what the Trusts and laboratories already used.
2. **Populate a FHIR repository, and gain the EU Health Data API.** Wiretapping the HL7 v2 flows into an off-the-shelf FHIR repository assembled the aggregate ([the general pattern](exchange.html#the-general-pattern)), and its FHIR RESTful API brought us into line with the Euridice EU Health Data API without changing any endpoint. The EU Laboratory Report then becomes an output of that aggregate.
3. **Use the API to move to FHIR Workflow, and eventually replace HL7 v2.** Once orders and reports are available through the API, FHIR Workflow can be introduced alongside HL7 v2, one Trust or one interaction at a time, using the options in
*FHIR Workflow alongside IHE LTW* (Diagnostics Interoperability Handbook). As more Order Placers and Order Fillers move over, HL7 v2 can be retired interaction by interaction rather than in a single switch-over.

```mermaid
flowchart LR
    S1["1. Canonical model<br/>EU Laboratory Report<br/>+ IHE LTW workflow<br/>(carried in HL7 v2)"]
    S2["2. FHIR repository<br/>aggregate<br/>EU Health Data API"]
    S3["3. FHIR Workflow<br/>alongside HL7 v2,<br/>then replacing it"]
    S1 --> S2 --> S3
```

At each stage the canonical model and the identifiers stay the same; what
changes is how the data is carried and who maintains the `Task`. That is why
the order matters. Starting with the workflow and a model aligned to the EU
semantics meant the later stages could follow without remodelling.

#### Messaging model

<img style="float:none;display:block;max-width:100%;padding:3px;" src="informatics-messaging-model.svg" alt="Messaging model: command and document messages"/>
<br clear="all"/>
<p class="figureTitle">Messaging model: command and document messages</p>

HL7 v2 messaging. Each system keeps what it records in its own database.

- **LAB-1, the order.** The Order Placer (a user) completes the Order Entry Template, an aggregate,
  which is stored in the EPR's database. It is sent to the Order Filler as a Command Message,
  `OML_O21`, which is also an aggregate: the whole order, "place this order".
- **LAB-3, the report.** Results arrive as document messages. Report Writing (a user) produces the
  report, stored in the LIMS's database. The **Report Message**, an aggregate sent as a document
  message (`ORU_R01`), goes to the ordering clinician (the Order Placer).

#### Messaging and document repository model

<img style="float:none;display:block;max-width:100%;padding:3px;" src="informatics-messaging-document-model.svg" alt="Messaging and document repository model: the Report Composition in the shared care record"/>
<br clear="all"/>
<p class="figureTitle">Messaging and document repository model: the Report Composition in the shared care record</p>

HL7 v2 messaging plus IHE XDS document sharing. The orders and the Report Message are unchanged.

- **LAB-3, the report.** The report now takes two forms, both aggregates: the **Report Message**
  (`ORU_R01`) to the ordering clinician, and the **Report Composition**. The Report Composition is
  mostly written to a shared care record's own database, often with an IHE XDS or MHD API, and that is
  how other clinicians read the report.

#### API and event model

<img style="float:none;display:block;max-width:100%;padding:3px;" src="informatics-api-event-model.svg" alt="API and event model: command and domain events, read through the FHIR Query API"/>
<br clear="all"/>
<p class="figureTitle">API and event model: command and domain events, read through the FHIR Query API</p>

FHIR Workflow events, IHE MHD and FHIR Query APIs.

Each system exposes its own data through its own **FHIR Query API**: the EPR the order, the LIMS the
report, and the shared care record the Report Composition. There is no central database. Behind each API can be a FHIR repository, an openEHR repository,
or the system's own database, and the order and the report can be stored there in any format. Only
the reads need to be FHIR.

- **LAB-1, the order.** The Command Message becomes a **Command Event** (`Task`: requested). The order
  is stored in the EPR, in any format, and the Order Filler reads it through the EPR's FHIR Query API.
- **LAB-3, the report.** The **Report Composition** is still an aggregate, and is written to the shared
  care record, where other clinicians read it, as in the previous model. The **Report Message** changes to an
  event plus the API: a **Domain Event** (report final) tells the ordering clinician (the Order Placer),
  who reads the report through the LIMS's FHIR Query API.

#### Domain Event = Resource

*Domain Event = Resource means the resource itself, without a `MessageHeader`. The same domain event
takes three forms:*

| Where it is | Form | Example |
|---|---|---|
| At rest, in an API | The resource | `GET Encounter/123` |
| Sent from system A to system B, between systems | The resource plus a `MessageHeader` (a FHIR Message) | `MessageHeader` + `Encounter` |
| Sent from A to B between internal systems | The resource, written with a RESTful interaction; the `MessageHeader` may be dropped | `PUT`, `POST` or `PATCH Encounter/123` |
{:.grid}

### 6. Where each model belongs

*To write: add a Domain Driven Design column, or rows for aggregates, commands and domain events.*

| Model | Owns | Doesn't own |
|---|---|---|
| Composition and clinical headings | How a document is presented to a clinician | Workflow: who acts next, and when |
| Archetypes and templates | The detailed structure of each clinical concept, and its terminology binding | How the concept is exchanged |
| Implementation models | How the data is exchanged, stored and queried | Clinical meaning, which they carry rather than define |
{:.grid}

This is the same division of labour as the
standards delivery chain:
one link, one owner, one artefact.

### 7. Lessons

*To write: review once the sections above are written; add a lesson on Domain Events and resource APIs.*

- **Bind to international terminology, not local picklists.** SNOMED CT and LOINC codes survive the
  journey through every model; typed-in lists don't.
- **Don't exchange the informatics model as is, and don't define meaning only in the implementation.**
  A template is not a message, and an HL7 v2 field is not a definition.
- **Map, don't merge.** One definition per data item, with a mapping to each model that carries it, is
  easier to keep right than one union model that tries to serve every group. 

> **Railway analogy:** [Diagnostic 'Rail' Network: Steam, diesel and electric](DiagnosticRailNetwork.html#steam-diesel-and-electric)
