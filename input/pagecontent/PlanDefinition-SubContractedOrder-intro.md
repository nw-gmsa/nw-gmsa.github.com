This PlanDefinition describes work sent to another laboratory, as IHE Inter-Laboratory Workflow (ILW)
LAB-35 and LAB-36, as a FHIR workflow definition. It is the process in the
[Sub Contract](ILW.html#sub-contract) scenario, and builds on
[Laboratory Order and Report (LAB-1 and LAB-3)](PlanDefinition-LaboratoryOrderAndReport.html).

```mermaid
flowchart LR
    O["Laboratory Order LAB-1<br/>Order Placer to laboratory A"] --> P["Perform part of the test<br/>(optional)"]
    O --> S["Sub-order LAB-35<br/>laboratory A to laboratory B"]
    S --> T[Laboratory B performs the test<br/>and writes its report]
    T --> R["Sub-order results LAB-36<br/>laboratory B to laboratory A"]
    R --> L["Laboratory Report LAB-3<br/>laboratory A to Order Placer"]
    L --> C[Close the loop]
```

| Action | Participant | Linked artefact |
|---|---|---|
| Laboratory Order (LAB-1) | Order Placer | [Laboratory Order message](MessageDefinition-laboratory-order.html) |
| Perform part of the test (optional) | Requestor (laboratory A) | |
| Sub-order (LAB-35) | Requestor (laboratory A) | [Laboratory Order message](MessageDefinition-laboratory-order.html), [Acknowledgement](MessageDefinition-acknowledgement.html) |
| Perform the test and write the report | Subcontractor (laboratory B) | |
| Sub-order results (LAB-36) | Subcontractor (laboratory B) | [R01 message](MessageDefinition-unsolicited-observation.html) |
| Laboratory Report (LAB-3) | Requestor (laboratory A) | [R01 message](MessageDefinition-unsolicited-observation.html) |
| Close the loop | Order Placer | |
{:.grid}

Laboratory A's Filler Order Number becomes the sub-order's placer number. In FHIR the sub-order is a
`ServiceRequest` with `intent` = `filler-order`, based on the original order. The Order Placer deals
only with laboratory A, whose report includes laboratory B's results.

The participants are the IHE actors [Order Placer](ActorDefinition-OrderPlacer.html),
[Requestor](ActorDefinition-Requestor.html) and [Subcontractor](ActorDefinition-Subcontractor.html). In
FHIR R4 a PlanDefinition can't reference an ActorDefinition, so each action names its actor in
`participant.role`.

### BPMN

<img style="float:none;display:block;max-width:100%;padding:3px;" src="PlanDefinition-SubContractedOrder-bpmn.svg" alt="Sub-contracted Order: BPMN"/>
<br clear="all"/>
<p class="figureTitle">Sub-contracted Order: BPMN view of this PlanDefinition</p>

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
DiagnosticReport (the Report). Download [PlanDefinition-SubContractedOrder.bpmn](PlanDefinition-SubContractedOrder.bpmn)
to open it in a BPMN tool, such as bpmn.io or Camunda Modeler.
