This PlanDefinition describes how a patient's admission, transfers and discharge, recorded on the central
PAS or EPR, reach every system on the patient's pathway, as
[IHE Patient Administration Management (PAM)](https://profiles.ihe.net/ITI/TF/Volume1/ch-14.html)
Patient Encounter Management (ITI-31).

| Action | Participant (IHE actor) | Signal (HL7 Table 0003) |
|---|---|---|
| Admit the patient | PAS or EPR (Patient Encounter Supplier) | `A01` admit |
| Transfer the patient (optional) | PAS or EPR (Patient Encounter Supplier) | `A02` transfer |
| Discharge the patient | PAS or EPR (Patient Encounter Supplier) | `A03` discharge |
| Update the local encounter | Hospital systems (Patient Encounter Consumers) | waits for `A01`, `A02`, `A03` |
| Admission and discharge noted (if on the pathway) | GP system | waits for `A01`, `A03` |
| Admission and discharge noted (if on the pathway) | Social care | waits for `A01`, `A03` |
{:.grid}

Each system keeps the encounter in its own repository. The encounter's identifier, the
[hospital spell](StructureDefinition-HospitalProviderSpellIdentifier.html) number, ties a patient's
orders and reports to the episode. Outside the hospital the events go through a regional or national
service rather than ITI-31 itself; which one is still to be confirmed. See also
[Encounter](StructureDefinition-Encounter.html).

### BPMN

<img style="float:none;display:block;max-width:100%;padding:3px;" src="PlanDefinition-PatientEncounterManagement-bpmn.svg" alt="Admissions, Transfers and Discharges (IHE PAM): BPMN"/>
<br clear="all"/>
<p class="figureTitle">Admissions, Transfers and Discharges (IHE PAM): BPMN view of this PlanDefinition</p>

The same process as a BPMN 2.0 diagram, generated from this PlanDefinition: one lane per actor, a task per
action, and sequence flows from `relatedAction`. **Messages** are BPMN message events, drawn as an
envelope: filled where an action sends a message, hollow where an action waits for one. **Signals** are
BPMN signal events, drawn as a triangle: filled where an action emits one (its HL7 Table 0003 code in
`action.code`), hollow where an action waits for one (a `named-event` `action.trigger`). A **data store** (a cylinder) shows where a record is persisted, named after the system it is written
to (EPR for an Order Placer, LIMS for an Order Filler), recorded as `action.output`. Download [PlanDefinition-PatientEncounterManagement.bpmn](PlanDefinition-PatientEncounterManagement.bpmn)
to open it in a BPMN tool, such as bpmn.io or Camunda Modeler.
