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
| Accept or reject the order | Order Filler | [Acknowledgement](MessageDefinition-acknowledgement.html) |
| Perform the test, write the report | Order Filler | |
| Laboratory Report (LAB-3) | Order Filler | [Laboratory Report message (R01)](MessageDefinition-unsolicited-observation.html) |
| Close the loop | Order Placer | |
{:.grid}

The participants are the IHE actors [Order Placer](ActorDefinition-OrderPlacer.html) and
[Order Filler](ActorDefinition-OrderFiller.html). In FHIR R4 a PlanDefinition can't reference an
ActorDefinition, so each action names its actor in `participant.role`.
