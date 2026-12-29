<div class="alert alert-danger" role="alert">
This page is a draft. It is being elaborated and is subject to change.
</div>

<div class="alert alert-info" role="alert">
This page is published from Chapter 5: Process Models of the Health Interoperability Handbook.
Edit the handbook, not this page.
</div>

A railway isn't only track and trains. It runs to a **working timetable** and
a rule book: which trains run between which stations, who may send a train
onto the line, what happens when one is cancelled, and how a train that has
been handed over at a junction carries on to its destination. The rules are
about the **process**, not about what each wagon carries.

Diagnostic testing is the same. This chapter is about the process: who asks
for a test, who accepts it, who does the work, who receives the report, and
how each report finds its way back to the order that asked for it. That
process is modelled by **IHE Laboratory Testing Workflow (LTW)**, for
pathology and genomics, and its radiology equivalent. What travels in each
message, the patient, the encounter, the order and the report, is the
subject of *Core Data Model* (Health Interoperability Handbook).

> **Railway analogy:** [Diagnostic 'Rail' Network: One line, or a network?](DiagnosticRailNetwork.html#one-line-or-a-network)

The chapter draws on our article *Standardising HL7 v2 for a Regional Genomic
Diagnostic Service* (draft, for HL7 Netherlands), which describes how NW
Genomics built one model for order and report exchange with around 30
hospitals and several laboratory systems. Its process sections are here; its
data sections are in chapter 7.

> **Before the process: the pathway.** A process model starts from a clinical
> pathway, usually from NICE or GIRFT. How a business analyst reads one is in
> *Clinical Pathways* (Health Interoperability Handbook).

### Background

#### NW Genomics

The Genomic Diagnostic Service for the North West (NW Genomics) is a new NHS
service. It became formally operational in April 2026, as part of a wider NHS
restructuring that consolidates diagnostic services:

- Pathology and radiology are consolidating at Integrated Care Board (ICB) level, each covering around 10 NHS Trusts (hospitals).
- Genomics is consolidated at a larger scale. Our service works with around **30 NHS Trusts**, each with its own EPR and integration engine.
- Internally, we took on **several Genomic Laboratory Information Management Systems (LIMS)**, each with its own HL7 v2 flavour.

We also serve Wales, especially North Wales, and hospitals outside the UK,
such as in Ireland and Norway.

> **Railway analogy:** [Diagnostic 'Rail' Network: Genomic testing is already a rail network](DiagnosticRailNetwork.html#genomic-testing-is-already-a-rail-network)

#### No national standard for diagnostics

NHS England's national FHIR services cover a narrow slice of hospital data
exchange, mostly the single hop from a hospital to the patient's GP. Inside
and between hospitals, orders and results travel as HL7 v2 through each
Trust Integration Engine (TIE). Formal UK HL7 v2 standards are few: an NHS
England ADT specification aligned to IHE Patient Administration Management
(PAM), and a Department of Health and Care Wales (DHCW) HL7 v2.5.1 `ORU_R01`
standard. There was no English standard for diagnostic orders and reports.

So each new integration was pairwise, mapping one supplier's v2 flavour to
another's. That is the problem we had to solve, at the scale of 30 hospitals
and several LIMS.

> **Railway analogy:** [Diagnostic 'Rail' Network: The gauge problem](DiagnosticRailNetwork.html#the-gauge-problem)

### The closed loop

Inside an NHS Trust, a diagnostic test is a **closed loop**. The order goes
out, and the report comes back to whoever asked for it, matched to the
original order.

In the language of [Diagnostic 'Rail' Network](DiagnosticRailNetwork.html#steam-diesel-and-electric),
each is a **message train**. The **order train** leaves the hospital with two
wagons: the **Patient**, labelled with the NHS Number and MRN, and the
**Service Request**, labelled with the Order Placer Number and the test code.
The **report train** comes back from the laboratory with the **Diagnostic
Report**, which quotes the same Order Placer Number, the **Observation**
results, and the same **Service Request** and **Patient** wagons.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="order_report_trains.svg" alt="The order goes out, the report comes back"/>
<br clear="all"/>
<p class="figureTitle">The order goes out, the report comes back</p>

*The order message train carries the Patient and Service Request wagons to the laboratory. The report message train brings back the Diagnostic Report, the Observation results, the Service Request and the Patient. Because the Diagnostic Report quotes the same Order Placer Number, the hospital can match the report to its order and close it.*

The wagon names are the FHIR resource names, but the wagons are the same
whichever locomotive pulls them: HL7 v2 `OML_O21` and `ORU_R01`, or FHIR.

The NW Genomics Implementation Guide describes this loop, IHE LTW LAB-1 and LAB-3, as a FHIR
workflow definition:
[PlanDefinition: Laboratory Order and Report](PlanDefinition-LaboratoryOrderAndReport.html).

<img style="float:none;display:block;max-width:100%;padding:3px;" src="PlanDefinition-LaboratoryOrderAndReport-bpmn.svg" alt="Laboratory Order and Report: BPMN view of the PlanDefinition"/>
<br clear="all"/>
<p class="figureTitle">Laboratory Order and Report: BPMN view of the PlanDefinition</p>

*Laboratory Order and Report as BPMN, generated from the PlanDefinition: one lane per actor and a task per action. The BPMN 2.0 file, [PlanDefinition-LaboratoryOrderAndReport.bpmn](PlanDefinition-LaboratoryOrderAndReport.bpmn), opens in BPMN tools such as Camunda Modeler, or [open it in the BPMN editor](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/bpmn-viewer.html?diagram=PlanDefinition-LaboratoryOrderAndReport&from=05-ProcessModels.html) to view and edit it in your browser.*

### A process model, mapped to IHE LTW

We started from the clinical workflow, not from a message format. With the
Trusts and laboratories we documented each use case as a process: who asks
for a test, who accepts it, who does the work and who receives the report.

We then mapped the process model to **IHE LTW** actors and transactions, with
IHE **Inter-Laboratory Workflow (ILW)** for work sent from one laboratory to
another:

| Process step | IHE actors | IHE transaction |
| --- | --- | --- |
| Hospital orders a test | Order Placer to Order Filler | LAB-1 Placer Order Management |
| Laboratory reports back | Order Filler to Order Placer (or Result Tracker) | LAB-3 Order Results Management |
| Laboratory sends work to an analyser or analytic pipeline | Order Filler to Automation Manager | LAB-4 Work Order Management |
| Analyser or pipeline returns results | Automation Manager to Order Filler | LAB-5 Test Results Management |
| Laboratory sub-contracts to another laboratory | Requesting laboratory to subcontracting laboratory | **IHE ILW**: LAB-35 Sub-order management, LAB-36 Sub-order results delivery |
{:.grid}

IHE LTW is built on event messaging in HL7 v2.5.1, so the process model gave
us the messages directly: `OML_O21` for orders and `ORU_R01` for results. We
chose **one version, v2.5.1**: Wales already uses it, IHE LTW is built on it,
and it maps well to FHIR R4 through the
[HL7 v2-to-FHIR Implementation Guide](https://build.fhir.org/ig/HL7/v2-to-fhir/index.html).

**Messages and signals.** The processes talk to each other in two ways. **Messages** carry the order and
the report between the Order Placer and the Order Filler: the laboratory order (`O21`) and the laboratory
report (`R01`), whose payload is the point. **Signals** mark the points where the specimen changes state:
collected (`S39`), dispatched (`S41`), arrived (`S42`), accepted (`S43`) or rejected (`S44`). A signal
carries little beyond the fact that it happened, and anyone interested, such as a Specimen Event Tracker,
can wait for it; see
*signals, when events are emitted* (Health Interoperability Handbook).
The PlanDefinitions and BPMN diagrams in this chapter show both: a BPMN message event is an envelope, and a
signal event a triangle, filled where it is sent and hollow where it is waited for.

**The order's own signals: O51 Task status.** Alongside the messages, the order signals each change in its
status, as `O51` with the FHIR `Task` status:

- **Task created**, when the order is placed: the Order Placer sends the order (`O21`) and signals it.
- **Task accepted** or **Task rejected**, when the order is received. This is a choice, drawn as a BPMN
  exclusive gateway (a diamond): an accepted order continues, a rejected one stops the process, in a signal
  end event. In the PlanDefinition it is an action group with `selectionBehavior` exactly-one.
- **Task completed**, only when the whole order is complete. A report doesn't complete its order, not even
  a final report: an order may have several reports, such as a preliminary and a final report, or a
  pathology report and a genomic report sent on later. So the Order Filler signals completion separately,
  as its own `O51` (`ORC-5` = `CM`) after the last report. iGene doesn't populate `ORC-1` or `ORC-5`: it
  sends a further `ORU_R01` with no `OBX` segments after the report, and the RIE converts that to the `O51`
  (`Task` completed).
  The BPMN diagrams in this chapter have one report per order, so the completion signal is drawn on the
  report step.

**Messages persist, at both ends.** A message is a document, and both ends keep its content in their own
local repository. For the laboratory order (LAB-1, or LAB-35 between laboratories), the Order Placer
persists the **Order** it sends, and the Order Filler persists the Order it receives. For the laboratory
report (LAB-3, or LAB-36), the laboratory persists the **Report** when it creates it, alongside the order
it received, and the receiver persists the Report it receives. An Order Placer generally writes its
orders and reports to a single **Electronic Patient Record (EPR)**, and an Order Filler to a single
**Laboratory Information Management System (LIMS)**; see [Informatics and Implementation Models: aggregates](InformaticsModels.html#aggregates).
In the BPMN diagrams a data store (a cylinder) under a task shows the system the Order or Report is
written to, and what it keeps.

### Several closed, related loops

We then checked the IHE LTW interaction models against our use cases. They
matched. In particular, LTW, with its companion profile ILW for work between
laboratories, already splits the workflow into **several closed, but related,
referral and report loops**:

```mermaid
flowchart LR
    OP["Order Placer<br/>(NHS Trust)"]
    OF["Order Filler<br/>(NW Genomics LIMS)"]
    SUB["Sub-contracted<br/>laboratory"]
    AM["Automation Manager<br/>(analyser, analytic pipeline)"]

    OP -- "LAB-1 order" --> OF
    OF -- "LAB-3 report" --> OP
    OF -- "ILW LAB-35 sub-order" --> SUB
    SUB -- "ILW LAB-36 results" --> OF
    OF -- "LAB-4 work order" --> AM
    AM -- "LAB-5 results" --> OF
```

Each loop is closed: every report can be matched back to the order that asked
for it, using the Placer and Filler Order Numbers. The loops are related: a
sub-contracted or work order is a child of the hospital's order, linked
through the Filler Order Number.

#### Who raises the order: order types

Laboratories also raise orders of their own, and IHE LTW gives each kind its
own transaction. In FHIR we tell them apart with `ServiceRequest.intent`; each
child order points back to its parent through the parent's Filler Order
Number.

| Order type | FHIR intent | IHE transaction | Based on |
| --- | --- | --- | --- |
| Laboratory order | `order` | LAB-1 | The clinician's request |
| Sub-contracted order | `filler-order` | ILW LAB-35 | The original placer order |
| Reflex order | `reflex-order` | ILW LAB-35, or internal | The report or result that triggered it |
| Work order | `instance-order` | LAB-4 | The laboratory order |
{:.grid}

#### Orders the laboratory raises: reflex orders

A **reflex order** is the one most often missed. The laboratory sees a result
that needs following up, such as a tumour biopsy that needs a genomic panel,
and orders the further test itself, without waiting for the hospital to ask.
For that order, the pathology laboratory becomes the Order Placer.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="reflex_trains.svg" alt="Reflex orders: one order leads to another"/>
<br clear="all"/>
<p class="figureTitle">Reflex orders: one order leads to another</p>

*1: the hospital orders a biopsy (ORD-0001), and pathology gives it its own Filler Order Number, LAB-9001. 2: pathology reflexes a tumour panel to genomics, based on LAB-9001. 3: the genomic report comes back to pathology, based on LAB-9001. 4: both reports reach the hospital. The genomic report quotes LAB-9001, so the hospital can link it to its own order, although it never placed the genomic order itself.*

The Filler Order Number is what holds the chain together. The hospital only
knows its own Order Placer Number, but every report it receives quotes the
laboratory's Filler Order Number, and so does every order the laboratory
raises from it. In IHE terms the reflex to another laboratory is sent as an
ILW sub-order (`LAB-35`), like a [sub-contracted order](#work-sent-to-another-laboratory-sub-contracted-orders); see
*closing the loop* (Health Interoperability Handbook)
for the order types and how the parent is carried in HL7 v2 and FHIR, and
Pathology to Genomics Reflex for the use
case. The NW Genomics Implementation Guide describes the process as a FHIR workflow definition:
[PlanDefinition: Reflex Order](PlanDefinition-ReflexOrder.html).

<img style="float:none;display:block;max-width:100%;padding:3px;" src="PlanDefinition-ReflexOrder-bpmn.svg" alt="Reflex Order: BPMN view of the PlanDefinition"/>
<br clear="all"/>
<p class="figureTitle">Reflex Order: BPMN view of the PlanDefinition</p>

*Reflex Order as BPMN, generated from the PlanDefinition: one lane per actor and a task per action. The BPMN 2.0 file, [PlanDefinition-ReflexOrder.bpmn](PlanDefinition-ReflexOrder.bpmn), opens in BPMN tools such as Camunda Modeler, or [open it in the BPMN editor](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/bpmn-viewer.html?diagram=PlanDefinition-ReflexOrder&from=05-ProcessModels.html) to view and edit it in your browser.*

#### Work sent to another laboratory: sub-contracted orders

Sometimes the laboratory that receives the order doesn't do all of the work
itself. It sends the test, or part of it, to another laboratory: one with the
equipment or the expertise it lacks, or one that has capacity when it
doesn't. This is a **sub-contracted order**, and IHE has a separate profile
for it: **Inter-Laboratory Workflow (ILW)**, with two transactions between
the requesting laboratory and the subcontracting laboratory:

- **LAB-35 Sub-order management**: the sub-order and the reply to it
  (`OML` / `ORL`).
- **LAB-36 Sub-order results delivery**: the results coming back (`ORU`).

<img style="float:none;display:block;max-width:100%;padding:3px;" src="subcontract_trains.svg" alt="Sub-contracted orders: the work is done elsewhere"/>
<br clear="all"/>
<p class="figureTitle">Sub-contracted orders: the work is done elsewhere</p>

*1: the hospital orders a tumour panel (ORD-0001) from laboratory A, which gives it its Filler Order Number, LAB-9001. 2: laboratory A sub-contracts the work to laboratory B, placing the sub-order under LAB-9001. 3: laboratory B returns its results to laboratory A, quoting LAB-9001 and its own number, SUB-5001. 4: laboratory A reports to the hospital, quoting ORD-0001 and LAB-9001.*

The numbers work the same way as for a reflex order. For the sub-order,
laboratory A is the Order Placer, and its own **Filler Order Number becomes
the sub-order's placer number**. Laboratory B adds its own filler number, and
quotes both on its results, so they come back to the right piece of work. In
FHIR the sub-order is a `ServiceRequest` with `intent` = `filler-order`,
based on the original order. The NW
Genomics Implementation Guide describes the process as a FHIR workflow definition:
[PlanDefinition: Sub-contracted Order](PlanDefinition-SubContractedOrder.html).

<img style="float:none;display:block;max-width:100%;padding:3px;" src="PlanDefinition-SubContractedOrder-bpmn.svg" alt="Sub-contracted Order: BPMN view of the PlanDefinition"/>
<br clear="all"/>
<p class="figureTitle">Sub-contracted Order: BPMN view of the PlanDefinition</p>

*Sub-contracted Order as BPMN, generated from the PlanDefinition: one lane per actor and a task per action. The BPMN 2.0 file, [PlanDefinition-SubContractedOrder.bpmn](PlanDefinition-SubContractedOrder.bpmn), opens in BPMN tools such as Camunda Modeler, or [open it in the BPMN editor](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/bpmn-viewer.html?diagram=PlanDefinition-SubContractedOrder&from=05-ProcessModels.html) to view and edit it in your browser.*

What's different is who the hospital deals with:

| | Sub-contracted order | Reflex order |
|---|---|---|
| **What is ordered** | The work the hospital asked for, done elsewhere | New work, triggered by a result |
| **Who reports to the hospital** | Laboratory A, in its own report, which includes laboratory B's results | Often both laboratories: the reflex result is a report of its own |
| **What the hospital sees** | Its own order, answered by laboratory A | Its own order, plus a report it never ordered, linked by laboratory A's Filler Order Number |
| **IHE** | ILW LAB-35 / LAB-36 | ILW LAB-35 / LAB-36 when sent to another laboratory, or internal |
{:.grid}

Sub-contracting is everyday work in NW Genomics. Some orders received in iGene
are sub-contracted to StarLIMS in Liverpool, cytogenetic results come back
from another laboratory system as sub-order results, and dWGS sub-orders from
North East and Yorkshire Genomics are being added. See
the Health Interoperability Handbook
for the current flows, and
*the same pathway at local level* (Health Interoperability Handbook)
for where ILW sits alongside LTW.

#### Following the specimen: IHE Specimen Event Tracking

The order and the specimen travel by different routes. The order goes electronically, ahead of the
specimen, behind it, or not at all; the specimen is collected, packaged, shipped and received at the
laboratory, where the two have to be reconciled. If the order hasn't arrived, reception transcribes it
from the specimen and its paperwork. Today this is generally a manual process.

**IHE Specimen Event Tracking (SET)** is the IHE profile for following the specimen. A **Specimen Event
Informer** at each step sends a specimen event (`LAB-40`) to a **Specimen Event Tracker**: collected
(`S39`), departed (`S41`), arrived (`S42`), accepted (`S43`) or rejected (`S44`), and on through
processing, storage and disposal. See
*existing events, and who triggers them* (Health Interoperability Handbook)
for the full set of specimen events, and
*tracking the wagons* (Health Interoperability Handbook) for the GS1 barcodes that identify the specimen
and its package at each step.

The NW Genomics Implementation Guide describes the process on its
[Specimen Transportation and Management](SpecimenTransportationAndManagement.html)
page, and as a FHIR workflow definition:
[PlanDefinition: Specimen Transportation and Management (IHE SET)](PlanDefinition-SpecimenEventTracking.html).

<img style="float:none;display:block;max-width:100%;padding:3px;" src="PlanDefinition-SpecimenEventTracking-bpmn.svg" alt="Specimen Transportation and Management: BPMN view of the PlanDefinition"/>
<br clear="all"/>
<p class="figureTitle">Specimen Transportation and Management: BPMN view of the PlanDefinition</p>

*Specimen Transportation and Management as BPMN, generated from the PlanDefinition: one lane per actor and a
task per action. The BPMN 2.0 file, [PlanDefinition-SpecimenEventTracking.bpmn](PlanDefinition-SpecimenEventTracking.bpmn), opens in BPMN tools such as Camunda Modeler, or [open it in the BPMN editor](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/bpmn-viewer.html?diagram=PlanDefinition-SpecimenEventTracking&from=05-ProcessModels.html) to view and edit it in your browser.*

#### Tests ordered together: the Placer Group Number

A clinician rarely asks for one test at a time. A set of blood tests (a full
blood count, urea and electrolytes, liver function) is requested together,
from one request form and often one sample. Each test is still its own order
with its own Order Placer Number, because each is reported separately, often
hours apart. What says they belong together is the **Placer Group Number**
.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="placer_group_trains.svg" alt="Tests ordered together"/>
<br clear="all"/>
<p class="figureTitle">Tests ordered together</p>

*One order train carries three Service Request wagons, each with its own Order Placer Number and the same Placer Group Number. The reports come back on separate trains as each test is finished, each quoting both numbers. When all three are back, the hospital knows the whole request is complete.*

The group number lets the hospital:

- **show the results together**, as the request the clinician made, rather
  than as three unrelated reports;
- **know when the request is complete**: all the tests in the group have
  reported, or the remaining ones are outstanding. The laboratory can announce
  this with a single event for the group: see
  *the request is complete* (Health Interoperability Handbook);
- **handle the request as one** when it is cancelled or the sample is
  rejected.

The same idea appears in genomics, in both directions. A family test (a
**trio**: a child and both parents) is one request made of an order for each
family member, grouped by the referral. And one genomic order can produce
several reports, such as an early report on a targetable variant and a later
full panel report, which the group number keeps together. 

#### One spell, many orders

It is the identifier that brings reports from **different diagnostic
services** together. A suspected cancer work-up may need a CT scan, a biopsy
and a genomic test. Each report comes back by its own route, but if each
carries the same spell number, the hospital can put them side by side for the
MDT. Without it, each report is linked only to the patient, and someone has
to work out by hand which reports belong to this episode and which to an
unrelated one.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="spell_trains.svg" alt="One spell, many orders"/>
<br clear="all"/>
<p class="figureTitle">One spell, many orders</p>

*Three orders leave the hospital for radiology, pathology and genomics. Each carries an **Encounter** wagon with the same spell number, and so does each report train that comes back. Each order still closes its own loop with its Order Placer Number; the spell number ties the loops together.*

The spell number itself, and how it is carried in HL7 v2 and FHIR, is in
*the encounter wagon* (Health Interoperability Handbook).

#### Reports nobody ordered: unsolicited reports

If a report comes back without it, the report is **unsolicited**. The
hospital can file it against the patient, but it can't tell which order it
answers, so the order stays open and someone has to match it by hand. This
matters most when orders and reports travel by different routes: an order
placed through a national service such as GOMS or eRS, and a report returned
through another.

Some reports are unsolicited by design. A patient admitted as an emergency to
another hospital may have blood tests and scans there, and the results can be
sent on to the hospital that normally cares for them, or to their GP. Those
reports answer **someone else's** orders: they quote the other hospital's
order numbers, its MRN and its spell, not ours. They can't close an order or
join one of our spells. The only link is the patient, so the NHS Number,
checked against PDS, matters most here, and a clinician has to review what
arrives.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="unsolicited_trains.svg" alt="Unsolicited results: a train nobody booked"/>
<br clear="all"/>
<p class="figureTitle">Unsolicited results: a train nobody booked</p>

*Top: a report for our own order quotes our Order Placer Number and closes the order. Bottom: a report from another hospital, after an emergency admission there, arrives with no order of ours. It is matched to the patient only, by NHS Number, and reviewed by a clinician.*

#### Bounded contexts

Each loop is also a **bounded context**, in Domain Driven Design terms, with
its own data model. LAB-3, LAB-36 and LAB-5 all use `ORU_R01`, but they do not
carry the same content. Hospitals mostly asked for **report metadata plus a
PDF**. Laboratories and analytic pipelines exchange detailed, structured
genomic results. We did not have to invent this split. It was already present
in IHE LTW.

### Imaging: where IHE RAD overlaps with IHE LTW

Radiology's equivalent of IHE LTW is IHE Radiology **Scheduled Workflow.b (SWF.b)**. The two profiles share
the order loop between the person asking for the test (Order Placer) and the department doing it (Order
Filler). They differ inside the department, and in how the results are held and shared.

| Interaction | IHE LTW (pathology, genomics) | IHE RAD (radiology) | Overlap |
| --- | --- | --- | --- |
| Patient registration and updates | Carried in each order (`PID`, `PV1`); see [IHE PIX and PAM](#the-patient-and-the-encounter-ihe-pix-and-pam) | RAD-1 Patient Registration, RAD-12 Patient Update (`ADT`) | Same patient and encounter foundation |
| Order from the requester | LAB-1 Placer Order Management (`OML_O21`) | RAD-2 Placer Order Management (`OMG_O19`) | **Same pattern**: create, cancel or change an order (`ORC-1` order control), with the Order Placer Number |
| Order from the department | LAB-2 Filler Order Management | RAD-3 Filler Order Management | **Same pattern**: the department creates or changes the order on its side, with the Order Filler Number |
| Work inside the department | LAB-4 Work Order Management, LAB-5 Test Results Management (analysers, pipelines) | RAD-4 Procedure Scheduled, RAD-13 Procedure Update, RAD-5 Query Modality Worklist (modalities, DICOM) | Different: specific to each department |
| Report back | LAB-3 Order Results Management (`ORU_R01`) | RAD-128 Send Imaging Result (Results Distribution, a trial implementation supplement); RAD-28 Structured Report Export (`ORU^R01` from the Report Manager to an Enterprise Report Repository) | Similar purpose, but radiology's report transactions sit outside the SWF.b order loop |
| Sharing beyond the organisation | IHE XDS and XCA documents, or MHD | IHE XDS-I.b and XCA-I, for example RAD-75 Cross Gateway Retrieve Imaging Document Set, used by the [National Imaging Registry](APIPatterns.html#radiology-national-imaging-registry) | Both build on IHE ITI document sharing |
{:.grid}

**What this means.** The part the two profiles share is the **order lifecycle** between requester and
department: create, accept or reject, cancel, complete and report, matched on the Order Placer and Order
Filler Numbers. That is the part [HL7 Clinical Order Workflows (CoW)](https://build.fhir.org/ig/HL7/fhir-cow-ig/en/)
modernises, with a `ServiceRequest` and a `Task`. So one workflow standard could cover radiology, pathology
and genomics, while worklists, analysers and images stay specific to each department. It would complement the
document sharing standards (IHE XCA) already used by the National Imaging Registry: those share the reports,
and the workflow standard would coordinate the work. 

RAD transaction titles are from the IHE Radiology Technical Framework, Volume 2, Rev. 23.0 (2025-08-08).

### The patient and the encounter: IHE PIX and PAM

Every order and report is about a patient, and usually belongs to an encounter, such as a hospital spell.
Both are recorded centrally, on the hospital PAS or EPR, and every other system that holds the patient
needs to hear when they change. Unlike an order or a report, these changes are **signals**: a patient
registered or updated, a patient admitted, transferred or discharged. Each system that receives one keeps
its own copy in its local repository. 

#### Patient demographics: IHE PIX

When a patient is registered, or their demographics are updated, on the PAS or EPR, IHE **Patient
Identifier Cross-referencing (PIX)** spreads the change. The PAS or EPR, as **Patient Identity Source**,
sends a Patient Identity Feed (`ITI-8`) to the **PIX Manager**, a master patient index or the integration
engine: register (`A04`), update (`A08`) or merge (`A40`). The PIX Manager links the patient's identifiers
across systems, such as the PAS number, the NHS Number and each system's own identifier, and tells each
**PIX Consumer**, such as the LIMS, RIS or pharmacy system, with a PIX Update Notification (`ITI-10`,
`A31`). A consumer can also ask the PIX Manager for a patient's identifiers (PIX Query, `ITI-9`). The data
stores use the IHE PIXm and PMIR actor names: the PIX Manager writes the cross-reference to the **Patient
Identifier Cross-reference Manager**, and each other system keeps the patient in its own **Patient
Identity Registry**. In IHE
Patient Administration Management (PAM), the same changes are `A28` (add person) and `A31` (update person),
on `ITI-30`.

The NW Genomics Implementation Guide describes this as a FHIR workflow definition:
[PlanDefinition: Patient Demographics Update (IHE PIX)](PlanDefinition-PatientIdentityFeed.html).

<img style="float:none;display:block;max-width:100%;padding:3px;" src="PlanDefinition-PatientIdentityFeed-bpmn.svg" alt="Patient Demographics Update (IHE PIX): BPMN view of the PlanDefinition"/>
<br clear="all"/>
<p class="figureTitle">Patient Demographics Update (IHE PIX): BPMN view of the PlanDefinition</p>

*Patient demographics as BPMN, generated from the PlanDefinition: each change is a signal, and each system
keeps the patient in its own repository. The BPMN 2.0 file,
[PlanDefinition-PatientIdentityFeed.bpmn](PlanDefinition-PatientIdentityFeed.bpmn), opens in BPMN tools such as Camunda Modeler, or [open it in the BPMN editor](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/bpmn-viewer.html?diagram=PlanDefinition-PatientIdentityFeed&from=05-ProcessModels.html) to view and edit it in your browser.*

#### Admissions, transfers and discharges: IHE PAM

Admissions, transfers and discharges are recorded on the central PAS or EPR, and distributed as IHE
**Patient Administration Management (PAM) Patient Encounter Management** (`ITI-31`). The PAS or EPR, as
**Patient Encounter Supplier**, signals each event: admit (`A01`), transfer (`A02`) and discharge (`A03`).
Each **Patient Encounter Consumer** keeps the encounter in its own repository:

- **the other hospital systems**, always, so that orders and results carry the right spell and location;
- **the GP system**, when the GP practice is on the patient's pathway;
- **social care**, when it is on the patient's pathway, for example arranging care for discharge.

Outside the hospital the events go through a regional or national service rather than `ITI-31` itself;
which one is still to be confirmed. 

The NW Genomics Implementation Guide describes this as a FHIR workflow definition:
[PlanDefinition: Admissions, Transfers and Discharges (IHE PAM)](PlanDefinition-PatientEncounterManagement.html).

<img style="float:none;display:block;max-width:100%;padding:3px;" src="PlanDefinition-PatientEncounterManagement-bpmn.svg" alt="Admissions, Transfers and Discharges (IHE PAM): BPMN view of the PlanDefinition"/>
<br clear="all"/>
<p class="figureTitle">Admissions, Transfers and Discharges (IHE PAM): BPMN view of the PlanDefinition</p>

*Admissions, transfers and discharges as BPMN, generated from the PlanDefinition. The GP system and social
care are dashed: they receive the events only when they are on the patient's pathway. The BPMN 2.0 file,
[PlanDefinition-PatientEncounterManagement.bpmn](PlanDefinition-PatientEncounterManagement.bpmn), opens in BPMN tools such as Camunda Modeler, or [open it in the BPMN editor](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/bpmn-viewer.html?diagram=PlanDefinition-PatientEncounterManagement&from=05-ProcessModels.html) to view and edit it in your browser.*

### Process and data: two branches

Each use case answers three questions in order: **why** (the clinical or
operational problem), **what** (the workflow and information needed) and
**how** (the implementation between systems). Underneath, two branches run
in parallel and meet in one place:

```mermaid
flowchart LR
    A["Clinical pathway"] --> B["Workflow<br/>requirements"]
    B --> G["Process model<br/>(IHE LTW, HL7 v2)"]
    A --> C["Information<br/>requirements"]
    C --> D["Data model<br/>(FHIR Questionnaire,<br/>openEHR template)<br/>first normal form"]
    G --> E["Canonical data model"]
    D --> E
    E --> V2["HL7 v2.5.1<br/>OML_O21, ORU_R01"]
    E --> FHIR["FHIR R4<br/>ServiceRequest, DiagnosticReport,<br/>Observation, Specimen"]
    E --> OTH["Other carriers<br/>(XDS, ASTM, CSV)"]
```

**Workflow requirements** align naturally with IHE and HL7 v2: actors,
transactions and message interactions ([above](#a-process-model-mapped-to-ihe-ltw)). **Information
requirements** align more with FHIR profiles and openEHR. The canonical data
model is where the two are reconciled.

The models are layered **Base, Core, Specialty**. HL7 v2 and FHIR are the
base. A core model constrains the base for a nation or region, as US Core
does in the US. A specialty model, here genomics, constrains the core for one
clinical domain. We reused existing core work from Wales, Yorkshire and
Humber, and Europe rather than starting again.

This split helped us recognise four common ways projects go wrong:

- **Semantic-only modelling.** Large programmes invest in the clinical data model but not in the workflow it has to travel inside, including the practitioner and organisation data that workflow needs.
- **Workflow-only modelling.** Local projects lean on supplier HL7 for the workflow, with a semantic model local to one supplier or site. Often a PDF becomes the easier option.
- **Skipping the modelling.** Building directly against base HL7 v2, FHIR or UK Core.
- **Modelling in one standard only.** Discarding a working Base, Core and Specialty stack in one standard to rebuild it in another.

The data branch, and the canonical model where the two meet, are in
*Core Data Model* (Health Interoperability Handbook).

### Use case examples

The process model is easiest to see in a real pathway. Each example starts from the as-is process, as
the clinical teams describe it, and maps it to IHE LTW actors and transactions.

#### NW Children's Cancer: blood tests during treatment

A child on a cancer pathway in the North West is treated by a **Primary Treatment Centre (PTC)**, with
care closer to home from a **Community Nurse** or a **Paediatric Oncology Shared Care Unit (POSCU)**.
During treatment the child has regular blood tests, and the results can change the treatment plan.
This is a pathology example, not a genomic one, but genomic tests follow a similar pattern, and the
same blood sample can lead to ctDNA testing.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="usecase-nw-childrens-cancer.svg" alt="NW Children's Cancer: blood tests during treatment, as-is process"/>
<br clear="all"/>
<p class="figureTitle">NW Children's Cancer: blood tests during treatment, as-is process</p>

*Each data store (a cylinder) marks where an order or report is persisted. The Community Nurse or POSCU
and the laboratory each keep the Order and the Report. The PTC has neither: the report is forwarded to it
by email, so no message persists it in the PTC's own record.*

The as-is process, from the NW Children's Cancer
Test Orders and Results
analysis:

1. The PTC requests a blood test.
2. The Community Nurse or POSCU takes the blood sample and documents the specimen details.
3. A laboratory order is created and sent to the laboratory.
4. The laboratory performs the test and writes the report.
5. The report is sent to the Community Nurse or POSCU, and then on to the PTC.
6. The Community Nurse or POSCU phones the PTC to say the results have been sent, and to confirm they
   have arrived.
7. If the PTC can't read the results, usually because of a defective message, it phones the Community
   Nurse or POSCU, who sends them again in another format: by phone, or written out.
8. The PTC may change the child's prescription, or recall the child for more tests. If the prescription
   changes, the PTC must tell the POSCU.

**Mapped to IHE LTW:**

| Step | Who | IHE LTW actor | Transaction |
|---|---|---|---|
| Blood test requested | PTC clinician | The requesting clinician: not the Order Placer system | |
| Sample taken, order created and sent | Community Nurse or POSCU | Order Placer | LAB-1 |
| Test performed, report written | Laboratory | Order Filler | |
| Report sent to the Community Nurse or POSCU | Laboratory | Order Filler to Order Placer | LAB-3 |
| Report reaches the PTC | Today, forwarded by the Community Nurse or POSCU | Order Result Tracker (the PTC, as a copy recipient) | LAB-3 |
| "Results sent, and received?" | By phone | None: a workflow event | |
| Prescription changed | PTC to POSCU | Outside LTW: a treatment event | |
{:.grid}
{:.grid}

**What the process model shows:**

- **The requester and the Order Placer are different.** The PTC clinician asks for the test, but the
  order is placed by the Community Nurse or POSCU. The order needs to carry both: the PTC clinician as the
  ordering provider, and the PTC as a copy recipient (`OBR-28` Result Copies To in HL7 v2).
- **The PTC should be a recipient in its own right.** As an Order Result Tracker it would receive the
  report directly, rather than by forwarding.
- **The phone calls are missing events.** "Results sent" and "results received" are exactly the workflow
  events in *event notifications* (Health Interoperability Handbook). A prescription change is an
  event too, outside the laboratory workflow.
- **The PTC has no copy of its own.** The data stores show who keeps the order and the report: the
  Community Nurse or POSCU and the laboratory each keep both. But the report reaches the PTC by email, so
  nothing persists it to the PTC's record. As an Order Result Tracker, the PTC would
  receive the report as a message and keep it.
- **Unreadable results are a data contract problem.** A report the PTC can't read was sent in a form the
  receiving system doesn't accept: see
  [Informatics and Implementation Models: data contracts](InformaticsModels.html#data-contracts).

The NW Genomics Implementation Guide describes this process as a FHIR workflow definition:
[PlanDefinition: NW Children's Cancer](PlanDefinition-NWChildrensCancerBloodTest.html).

<img style="float:none;display:block;max-width:100%;padding:3px;" src="PlanDefinition-NWChildrensCancerBloodTest-bpmn.svg" alt="NW Children's Cancer: blood tests during treatment: BPMN view of the PlanDefinition"/>
<br clear="all"/>
<p class="figureTitle">NW Children's Cancer: blood tests during treatment: BPMN view of the PlanDefinition</p>

*NW Children's Cancer: blood tests during treatment as BPMN, generated from the PlanDefinition: one lane per actor and a task per action. The BPMN 2.0 file, [PlanDefinition-NWChildrensCancerBloodTest.bpmn](PlanDefinition-NWChildrensCancerBloodTest.bpmn), opens in BPMN tools such as Camunda Modeler, or [open it in the BPMN editor](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/bpmn-viewer.html?diagram=PlanDefinition-NWChildrensCancerBloodTest&from=05-ProcessModels.html) to view and edit it in your browser.*

#### Pathology to genomics: a reflex order

A genomic test often follows on from a pathology test. The pathology result shows that a genomic test is
needed, and the pathology laboratory sends the work on to genomics as a **reflex order**: no clinician
orders the genomic test. The example here is **Lynch syndrome screening in colorectal cancer**, taken from
the [Macmillan genomics toolkit](https://www.macmillan.org.uk/healthcare-professionals/innovation-in-cancer-care/genomics-toolkit/colorectal)
and [NICE DG27](https://www.nice.org.uk/guidance/dg27). Lynch syndrome is an inherited condition, caused
by a fault in a mismatch repair (MMR) gene, and all new colorectal cancers should have their tumour
screened for it. The same pattern applies to any pathology laboratory in the region sending work to the
genomics laboratory, for example lung cancer.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="usecase-pathology-genomics-reflex.svg" alt="Pathology to genomics reflex: colorectal cancer, Lynch syndrome screening, as-is process"/>
<br clear="all"/>
<p class="figureTitle">Pathology to genomics reflex: colorectal cancer, Lynch syndrome screening, as-is process</p>

*The genomic order is raised by pathology, not the clinician, and the genomic report comes back through
pathology. Each data store marks where an order or report is persisted: by the system that sent, received
or created it.*

The as-is process, from the Pathology to Genomics Reflex analysis:

1. The clinician orders pathology on a biopsy or resection.
2. Pathology confirms colorectal cancer, and screens the tumour for MMR deficiency, by
   immunohistochemistry (IHC) or microsatellite instability (MSI) testing. The pathology report goes back
   to the clinician.
3. If the tumour is MMR deficient, pathology sends a reflex order to genomics for **BRAF** or **MLH1
   promoter hypermethylation** testing, to separate inherited Lynch syndrome from a change found only in
   the tumour. The tumour block goes with it: no new specimen is collected.
4. Genomics tests the block and sends its report to pathology.
5. Pathology passes the genomic report on to the clinician.
6. If Lynch syndrome is still possible, the clinician orders a germline test (R210, Inherited MMR
   deficiency), with consent and a blood sample. This is a new order, **not** a reflex.

Today the step from pathology to genomics is largely paper-based, using the NW GLH
[test request forms](https://mft.nhs.uk/nwglh/documents/test-request-forms/), and it adds directly to how
long a patient waits for a genomic result.

**Mapped to IHE LTW and ILW:**

| Step | Who | IHE actor | Transaction |
|---|---|---|---|
| Pathology ordered | Clinician, Trust EPR | Order Placer | LAB-1 |
| Cancer confirmed, MMR screened | Pathology LIMS | Order Filler | |
| Pathology report | Pathology LIMS to Trust EPR | Order Filler to Order Placer | LAB-3 |
| Reflex order, tumour block sent | Pathology LIMS to genomics LIMS | Requestor to Subcontractor | LAB-35; the block is a specimen event (`S41`) |
| Genomic report | Genomics LIMS to pathology LIMS | Subcontractor to Requestor | LAB-36 |
| Genomic report to the clinician | Pathology LIMS to Trust EPR | Order Filler to Order Placer | LAB-3 |
| Germline test | Clinician | Order Placer: a new order | LAB-1 |
{:.grid}
{:.grid}

**What the process model shows:**

- **The laboratory places the order.** Pathology is the Order Filler for the clinician's order and the
  Order Placer, as Requestor, for the genomic one: the [reflex order](#orders-the-laboratory-raises-reflex-orders)
  pattern above.
- **The original order placer has to travel with the reflex order.** The clinician's EPR receives a
  genomic report for an order it never placed. The reflex order carries the pathology report as a prior
  result, with the clinician's order number, the requesting clinician and the ordering Trust, so the
  report can be filed against the original pathology order. Some LIMS lose this today; see the Epic Beaker
  case study in the analysis.
- **Every order and report is kept at both ends.** The Trust EPR and pathology each keep the pathology
  order and report. Pathology and genomics each keep the reflex order. Genomics keeps the genomic report it
  creates, and pathology and the Trust EPR each keep the copy they receive. Each copy is right for its
  owner, and the order numbers keep them linked.
- **Who receives the genomic report is open.** It reaches the clinician only through pathology. ** Its journey is the [specimen event tracking](#following-the-specimen-ihe-specimen-event-tracking)
  pattern: departed from pathology, arrived at genomics.
- **The germline test is not a reflex.** It needs consent and a new sample, so it is a new order by the
  clinician, and starts a new closed loop.

The NW Genomics Implementation Guide describes this process as a FHIR workflow definition:
[PlanDefinition: Pathology to Genomics Reflex](PlanDefinition-PathologyToGenomicsReflexLynch.html).

<img style="float:none;display:block;max-width:100%;padding:3px;" src="PlanDefinition-PathologyToGenomicsReflexLynch-bpmn.svg" alt="Pathology to genomics reflex: BPMN view of the PlanDefinition"/>
<br clear="all"/>
<p class="figureTitle">Pathology to genomics reflex: BPMN view of the PlanDefinition</p>

*Pathology to genomics reflex as BPMN, generated from the PlanDefinition. The BPMN 2.0 file,
[PlanDefinition-PathologyToGenomicsReflexLynch.bpmn](PlanDefinition-PathologyToGenomicsReflexLynch.bpmn), opens in BPMN tools such as Camunda Modeler, or [open it in the BPMN editor](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/bpmn-viewer.html?diagram=PlanDefinition-PathologyToGenomicsReflexLynch&from=05-ProcessModels.html) to view and edit it in your browser.*

#### Cancer MDT: imaging, pathology and genomic reports together

<div class="alert alert-warning" role="alert">
<b>Draft:</b> this use case is put together from the handbook's own material, not yet from a description
by the clinical teams. The steps need to be confirmed with an MDT.
</div>

Planning a patient's cancer treatment is usually done by a **Multi-Disciplinary Team (MDT)**. The MDT
needs the reports behind the diagnosis: the staging imaging from radiology, the histopathology from
pathology, and the genomic results. Each comes from its own closed loop, so the MDT is where the loops
meet.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="usecase-mdt.svg" alt="Cancer MDT: imaging, pathology and genomic reports brought together, draft as-is process"/>
<br clear="all"/>
<p class="figureTitle">Cancer MDT: imaging, pathology and genomic reports brought together, draft as-is process</p>

*Three closed loops, one episode. Each service persists the order it received and the report it created,
and the hospital EPR persists each order it sent and each report it received. The MDT didn't place any of the orders: it gathers the reports from the EPR.*

The as-is process, as far as the handbook describes it:

1. A suspected cancer leads the hospital to order staging imaging, pathology, and genomic testing, which
   is often a [reflex from pathology](#pathology-to-genomics-a-reflex-order).
2. Each service persists its order, performs its test, persists its report, and sends it back: the imaging report, the
   pathology report, and the genomic report (through pathology for a reflex).
3. Each report is persisted in the hospital EPR, linked to the patient.
4. The MDT coordinator lists the patient for discussion and gathers the reports. Today this is largely by
   hand: someone works out which reports belong to this episode and which to an unrelated one.
5. The MDT discusses the patient and records the outcome: diagnosis, stage, treatment intent and the
   recommended plan, which may become a care plan.
6. The outcome is sent to the GP and the treating team, today usually as a PDF in an HL7 v2 `MDM_T02`
   message.

**Mapped to IHE:**

| Step | Who | IHE profile and actors | Transaction |
|---|---|---|---|
| Imaging ordered and reported | Trust EPR, radiology RIS | IHE Radiology: Order Placer, Order Filler | RAD-2 order (`OMG_O19`); imaging report (`ORU_R01`) |
| Pathology ordered and reported | Trust EPR, pathology LIMS | IHE LTW: Order Placer, Order Filler | LAB-1, LAB-3 |
| Genomic test ordered and reported | Trust EPR or pathology, genomics LIMS | IHE LTW, or ILW for a reflex | LAB-1 and LAB-3, or LAB-35 and LAB-36 |
| Reports gathered for the MDT | MDT coordinator | None today: by hand | |
| MDT case and outcome | MDT system | IHE XTB-WD (the MDT as a workflow) and MHD (the outcome as a document) | Outcome document (`MDM_T02` today) |
{:.grid}
{:.grid}

**What the process model shows:**

- **The MDT is a consumer, not an Order Placer.** It placed none of the orders, so no report is addressed
  to it. It needs to **find** the reports, not receive them.
- **The spell number ties the loops together.** Each loop closes with its own Order Placer Number. If each
  order and report also carries the same spell number, the reports can be gathered for the episode
  automatically: see [one spell, many orders](#one-spell-many-orders).
- **Gathering by hand is a missing query.** The reports are already persisted in the EPR. Finding them
  for the MDT is a query across repositories, the
  [API Composition](APIPatterns.html#3-api-composition-one-call-many-systems-one-result)
  pattern, or a document search in a shared care record
 .
- **The outcome references the reports.** The MDT outcome is a new record, persisted by the MDT system. 

The NW Genomics Implementation Guide describes this process as a draft FHIR workflow definition, to be
confirmed with an MDT:
[PlanDefinition: Cancer MDT (draft)](PlanDefinition-CancerMDT.html).

<img style="float:none;display:block;max-width:100%;padding:3px;" src="PlanDefinition-CancerMDT-bpmn.svg" alt="Cancer MDT: BPMN view of the draft PlanDefinition"/>
<br clear="all"/>
<p class="figureTitle">Cancer MDT: BPMN view of the draft PlanDefinition</p>

*Cancer MDT as BPMN, generated from the draft PlanDefinition. The imaging order has no MessageDefinition in
the Implementation Guide yet, but is still drawn as a message. The BPMN 2.0 file,
[PlanDefinition-CancerMDT.bpmn](PlanDefinition-CancerMDT.bpmn), opens in BPMN tools such as Camunda Modeler, or [open it in the BPMN editor](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/bpmn-viewer.html?diagram=PlanDefinition-CancerMDT&from=05-ProcessModels.html) to view and edit it in your browser.*

### Worked examples

Notebooks that work through this chapter's ideas, shown with their saved outputs:

- [Notebook 02: Work orders: a worked example with Task](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/notebooks/02-work-orders-worked-example.html)

### References

1. [NHS North West Genomics Implementation Guide](index.html)
2. [IHE Laboratory Testing Workflow (LTW)](https://wiki.ihe.net/index.php/Laboratory_Testing_Workflow) and [IHE Radiology Technical Framework](https://profiles.ihe.net/RAD/) (Scheduled Workflow.b, Results Distribution)
3. [HL7 Europe Laboratory Report](https://hl7.eu/fhir/laboratory/)
4. [EU Health Data API](https://build.fhir.org/ig/euridice-org/eu-health-data-api/en/index.html)
5. [HL7 FHIR Workflow](https://hl7.org/fhir/R4/workflow.html) and [FHIR Workflow Management Communication Patterns](https://hl7.org/fhir/workflow-management.html), Options G and H
6. [FHIR Subscriptions R5 Backport](https://hl7.org/fhir/uv/subscriptions-backport/)
7. [HL7 Australia AU eRequesting Implementation Guide](https://build.fhir.org/ig/hl7au/au-fhir-erequesting/)
8. [HL7 FHIR Genomics Reporting](https://build.fhir.org/ig/HL7/genomics-reporting/index.html) and the [HL7 v2.5.1 Laboratory Results Interface (LRI)](http://www.hl7.org/implement/standards/product_brief.cfm?product_id=279)
9. [IHE Mobile access to Health Documents (MHD)](https://profiles.ihe.net/ITI/MHD/)
10. Martin Fowler, [What do you mean by "Event-Driven"?](https://martinfowler.com/articles/201701-event-driven.html) (event-carried state transfer)
11. Gregor Hohpe and Bobby Woolf, *Enterprise Integration Patterns* (2003): [Wire Tap](https://www.enterpriseintegrationpatterns.com/patterns/messaging/WireTap.html) and [Aggregator](https://www.enterpriseintegrationpatterns.com/patterns/messaging/Aggregator.html)
12. Microsoft Azure Architecture Center: [CQRS pattern](https://learn.microsoft.com/en-us/azure/architecture/patterns/cqrs) and [Materialized View pattern](https://learn.microsoft.com/en-us/azure/architecture/patterns/materialized-view)
13. Xebia, [Domain Driven Design, part 3: read models](https://xebia.com/blog/domain-driven-design-part-3-read-models/)
14. Eric Evans, *Domain-Driven Design* (2003), and Vaughn Vernon, *Implementing Domain-Driven Design* (2013)
