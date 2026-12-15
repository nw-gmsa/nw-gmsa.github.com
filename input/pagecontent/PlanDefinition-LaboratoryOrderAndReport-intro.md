This PlanDefinition describes the closed loop of a diagnostic test, as IHE Laboratory Testing Workflow
(LTW) LAB-1 and LAB-3, as a FHIR workflow definition. It is the process on the
[Laboratory Order and Report](LTW.html#laboratory-order-and-report-lab-1-and-lab-3) page.

```mermaid
flowchart LR
    subgraph LAB1 [Laboratory Order LAB-1]
        direction TB
        F["Complete the order entry form<br/>(Questionnaire: GenomicTestOrder)"] --> S["Send the laboratory order<br/>(O21)"]
        F --> C[Collect the specimen] --> Ship[Ship the specimen]
    end
    LAB1 --> A[Accept or reject the order]
    A --> T[Perform the test]
    T --> W[Write the report]
    W --> R["Laboratory Report LAB-3<br/>(R01)"]
    R --> L[Close the loop]
```

| Action | Participant | Linked artefact |
|---|---|---|
| Laboratory Order (LAB-1) | Order Placer | |
| Complete the order entry form | Order Placer (clinician) | [Genomic Test Order](Questionnaire-GenomicTestOrder.html) |
| Send the laboratory order | Order Placer | [Laboratory Order message](MessageDefinition-laboratory-order.html) |
| Collect and ship the specimen | Specimen collection (clinician or nurse) | |
| Accept or reject the order | Order Filler | signal `O51` Task accepted, or Task rejected (the process stops) |
| Perform the test, write the report | Order Filler | |
| Laboratory Report (LAB-3) | Order Filler | [Laboratory Report message (R01)](MessageDefinition-unsolicited-observation.html) |
| Close the loop | Order Placer | |
{:.grid}

The participants are the IHE actors [Order Placer](ActorDefinition-OrderPlacer.html) and
[Order Filler](ActorDefinition-OrderFiller.html). In FHIR R4 a PlanDefinition can't reference an
ActorDefinition, so each action names its actor in `participant.role`.

### BPMN

<img style="float:none;display:block;max-width:100%;padding:3px;" src="PlanDefinition-LaboratoryOrderAndReport-bpmn.svg" alt="Laboratory Order and Report: BPMN"/>
<br clear="all"/>
<p class="figureTitle">Laboratory Order and Report: BPMN view of this PlanDefinition</p>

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
DiagnosticReport (the Report). Download [PlanDefinition-LaboratoryOrderAndReport.bpmn](PlanDefinition-LaboratoryOrderAndReport.bpmn)
to open it in a BPMN tool, such as bpmn.io or Camunda Modeler.
