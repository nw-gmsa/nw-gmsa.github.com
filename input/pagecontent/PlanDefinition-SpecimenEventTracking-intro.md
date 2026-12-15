This PlanDefinition describes the physical journey of a specimen from the patient to the laboratory,
with each step reported as an [IHE Specimen Event Tracking (SET)](https://www.ihe.net/uploadedFiles/Documents/PaLM/IHE_PaLM_Suppl_SET.pdf)
event, as a FHIR workflow definition. It is the process on the
[Specimen Transportation and Management](SpecimenTransportationAndManagement.html) page, and runs alongside
[Laboratory Order and Report (LAB-1 and LAB-3)](PlanDefinition-LaboratoryOrderAndReport.html): the order
and the specimen travel by different routes, and are reconciled at the laboratory.

| Action | Specimen Event Informer | Specimen event (HL7 Table 0003), sent on LAB-40 |
|---|---|---|
| Collect the specimen | Specimen collection: ward, clinic or phlebotomy | `S39` Specimen collection successful (`S40` if unsuccessful) |
| Package and ship | Hospital dispatch, courier | `S41` Specimen departed |
| Receive the specimen | Laboratory reception | `S42` Specimen arrived |
| Accept or reject the specimen | Laboratory reception | `S43` Specimen accepted, `S44` Specimen rejected |
{:.grid}

Each event goes to the **Specimen Event Tracker**, so anyone involved can see where the specimen is. The
identifiers that let reception match the specimen to its order are on the
[Specimen Transportation and Management](SpecimenTransportationAndManagement.html#key-identifiers) page,
with their GS1 barcodes. IHE SET is at Trial Implementation and is not adopted here: today this is
generally a manual process.

### BPMN

<img style="float:none;display:block;max-width:100%;padding:3px;" src="PlanDefinition-SpecimenEventTracking-bpmn.svg" alt="Specimen Transportation and Management: BPMN"/>
<br clear="all"/>
<p class="figureTitle">Specimen Transportation and Management: BPMN view of this PlanDefinition</p>

The same process as a BPMN 2.0 diagram, generated from this PlanDefinition: one lane per actor, a task per
action, and sequence flows from `relatedAction`. Download [PlanDefinition-SpecimenEventTracking.bpmn](PlanDefinition-SpecimenEventTracking.bpmn)
to open it in a BPMN tool, such as bpmn.io or Camunda Modeler.
