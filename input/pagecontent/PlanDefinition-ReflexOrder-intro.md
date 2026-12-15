This PlanDefinition describes an order the laboratory raises itself, as a FHIR workflow definition.
Sent to another laboratory, a reflex order is an IHE Inter-Laboratory Workflow (ILW) sub-order, LAB-35
and LAB-36. It is the process in the [Reflex Order](ILW.html#reflex-order) scenario, and builds on
[Laboratory Order and Report (LAB-1 and LAB-3)](PlanDefinition-LaboratoryOrderAndReport.html).

```mermaid
flowchart LR
    O["Laboratory Order LAB-1<br/>Order Placer to pathology"] --> P[Pathology performs the test]
    P --> R1["Laboratory Report LAB-3<br/>pathology's own report"]
    P --> X["Reflex order LAB-35<br/>pathology to genomics"]
    X --> G[Genomics performs the test<br/>and writes its report]
    G --> R2["Reflex report LAB-36<br/>genomics to pathology"]
    R2 --> R3["Reflex report LAB-3<br/>to the Order Placer"]
    R3 --> C["Close the loop<br/>(linked by pathology's Filler Order Number)"]
```

| Action | Participant | Linked artefact |
|---|---|---|
| Laboratory Order (LAB-1) | Order Placer | [Laboratory Order message](MessageDefinition-laboratory-order.html) |
| Perform the test | Requestor (e.g. pathology) | |
| Laboratory Report (LAB-3) | Requestor (e.g. pathology) | [R01 message](MessageDefinition-unsolicited-observation.html) |
| Reflex order (LAB-35) | Requestor (e.g. pathology) | [Laboratory Order message](MessageDefinition-laboratory-order.html) |
| Perform the reflex test and write the report | Subcontractor (e.g. genomics) | |
| Reflex report (LAB-36) | Subcontractor (e.g. genomics) | [R01 message](MessageDefinition-unsolicited-observation.html) |
| Reflex report to the Order Placer (LAB-3) | Requestor (e.g. pathology) | [R01 message](MessageDefinition-unsolicited-observation.html) |
| Close the loop | Order Placer | |
{:.grid}

For the reflex order the first laboratory becomes the Order Placer. In FHIR the reflex order is a
`ServiceRequest` with `intent` = `reflex-order`, based on the original order (`ServiceRequest.basedOn`).
The first laboratory's Filler Order Number holds the chain together: the reflex report quotes it, so the
original Order Placer can link a report it never ordered to its own order.

The participants are the IHE actors [Order Placer](ActorDefinition-OrderPlacer.html),
[Requestor](ActorDefinition-Requestor.html) and [Subcontractor](ActorDefinition-Subcontractor.html). In
FHIR R4 a PlanDefinition can't reference an ActorDefinition, so each action names its actor in
`participant.role`.

### BPMN

<img style="float:none;display:block;max-width:100%;padding:3px;" src="PlanDefinition-ReflexOrder-bpmn.svg" alt="Reflex Order: BPMN"/>
<br clear="all"/>
<p class="figureTitle">Reflex Order: BPMN view of this PlanDefinition</p>

The same process as a BPMN 2.0 diagram, generated from this PlanDefinition: one lane per actor, a task per
action, and sequence flows from `relatedAction`. **Messages** are BPMN message events, drawn as an
envelope: filled where an action sends a message (the MessageDefinition it depends on, such as the O21
laboratory order or R01 report), hollow where an action waits for one. The order's status is signalled as `O51` (the FHIR `Task` status): **created** when the order is placed,
**accepted** or **rejected** when it is received, and **completed** only when the whole order is complete
(the final report). Receiving an order is a choice, an action group with `selectionBehavior` exactly-one,
drawn as a BPMN exclusive gateway (a diamond): accepted continues, rejected ends the process in a signal
end event. **Signals**, the specimen events,
are BPMN signal events, drawn as a triangle: filled where an action emits one (its HL7 Table 0003 code in
`action.code`, such as S39, and the resource it changes in `action.output`), hollow where an action waits
for one. What an action waits for is a `named-event` `action.trigger`: a message by its MessageDefinition
label, or a signal. A **data store** (a cylinder) shows where a record is persisted, named after the system it is written
to: an Order Placer generally writes its orders and reports to a single Electronic Patient Record (EPR),
and an Order Filler to a single Laboratory Information Management System (LIMS). Both ends keep a copy:
the sender and the receiver of an order (LAB-1, LAB-35), and the laboratory that creates a report and its
receiver (LAB-3, LAB-36). This is recorded as `action.output` ServiceRequest (the Order) or
DiagnosticReport (the Report). Download [PlanDefinition-ReflexOrder.bpmn](PlanDefinition-ReflexOrder.bpmn)
to open it in a BPMN tool, such as bpmn.io or Camunda Modeler.
