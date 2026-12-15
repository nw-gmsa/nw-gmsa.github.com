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
DiagnosticReport (the Report). Download [PlanDefinition-SpecimenEventTracking.bpmn](PlanDefinition-SpecimenEventTracking.bpmn)
to open it in a BPMN tool, such as bpmn.io or Camunda Modeler.
