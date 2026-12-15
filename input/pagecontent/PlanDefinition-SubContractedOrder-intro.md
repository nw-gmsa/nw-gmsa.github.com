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
action, and sequence flows from `relatedAction`. Download [PlanDefinition-SubContractedOrder.bpmn](PlanDefinition-SubContractedOrder.bpmn)
to open it in a BPMN tool, such as bpmn.io or Camunda Modeler.
