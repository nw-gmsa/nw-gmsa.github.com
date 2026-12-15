This PlanDefinition describes how a patient's registration and demographic changes reach every hospital
system that holds the patient, as [IHE Patient Identifier Cross-referencing (PIX)](https://profiles.ihe.net/ITI/TF/Volume1/ch-5.html).

| Action | Participant (IHE actor) | Signal (HL7 Table 0003) |
|---|---|---|
| Register or update the patient | PAS or EPR (Patient Identity Source) | `A04` register, `A08` update, `A40` merge: Patient Identity Feed, ITI-8 |
| Cross-reference the identifiers | PIX Manager (master patient index or integration engine) | `A31` update person: PIX Update Notification, ITI-10 |
| Update the local patient | Hospital systems (PIX Consumers: LIMS, RIS, pharmacy) | waits for `A31`; can also query, ITI-9 |
{:.grid}

Each system keeps the patient. Using the IHE PIXm and PMIR actor names, the PIX Manager writes the
cross-reference to the **Patient Identifier Cross-reference Manager**, and each other system keeps the
patient in its own **Patient Identity Registry**. In IHE Patient Administration Management (PAM) the
same changes are `A28` (add person) and `A31` (update person), on ITI-30. See also
[Patient](StructureDefinition-Patient.html).

### BPMN

<img style="float:none;display:block;max-width:100%;padding:3px;" src="PlanDefinition-PatientIdentityFeed-bpmn.svg" alt="Patient Demographics Update (IHE PIX): BPMN"/>
<br clear="all"/>
<p class="figureTitle">Patient Demographics Update (IHE PIX): BPMN view of this PlanDefinition</p>

The same process as a BPMN 2.0 diagram, generated from this PlanDefinition: one lane per actor, a task per
action, and sequence flows from `relatedAction`. **Messages** are BPMN message events, drawn as an
envelope: filled where an action sends a message, hollow where an action waits for one. **Signals** are
BPMN signal events, drawn as a triangle: filled where an action emits one (its HL7 Table 0003 code in
`action.code`), hollow where an action waits for one (a `named-event` `action.trigger`). A **data store** (a cylinder) shows where a record is persisted, named after the system it is written
to (EPR for an Order Placer, LIMS for an Order Filler), recorded as `action.output`. Download [PlanDefinition-PatientIdentityFeed.bpmn](PlanDefinition-PatientIdentityFeed.bpmn)
to open it in a BPMN tool, such as bpmn.io or Camunda Modeler.
