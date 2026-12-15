This PlanDefinition describes a genomic test that follows on from a pathology test, as a FHIR workflow
definition, using Lynch syndrome screening in colorectal cancer as the example. It is a use case of the
[Reflex Order](PlanDefinition-ReflexOrder.html) pattern: the clinician orders pathology (IHE LTW LAB-1),
and pathology, finding the tumour mismatch repair (MMR) deficient, reflexes the tumour block to genomics
(IHE ILW LAB-35). The genomic report comes back through pathology (LAB-36, then LAB-3).

| Action | Participant | Message or signal |
|---|---|---|
| Order pathology | Clinician (Order Placer, Trust EPR) | [Laboratory Order (O21)](MessageDefinition-laboratory-order.html), LAB-1 |
| Accept or reject the order | Pathology (Order Filler) | receives and persists the order; signal `O51` Task accepted, or Task rejected |
| Confirm cancer; MMR IHC / MSI | Pathology (Order Filler) | |
| Send the pathology report | Pathology (Order Filler) | [Laboratory Report (R01)](MessageDefinition-unsolicited-observation.html), LAB-3 |
| Reflex order: BRAF / MLH1 methylation | Pathology (Requestor) | [Laboratory Order (O21)](MessageDefinition-laboratory-order.html), LAB-35 |
| Send the tumour block | Pathology (Requestor) | signal `S41` Specimen departed |
| Accept or reject the reflex order | Genomics (Subcontractor) | receives and persists the reflex order; signal `O51` Task accepted, or Task rejected |
| BRAF / MLH1 methylation | Genomics (Subcontractor) | |
| Genomic report | Genomics (Subcontractor) | [Laboratory Report (R01)](MessageDefinition-unsolicited-observation.html), LAB-36 |
| Send the genomic report | Pathology (Requestor) | [Laboratory Report (R01)](MessageDefinition-unsolicited-observation.html), LAB-3 |
| Germline test R210 (if Lynch still possible) | Clinician | a new order, not a reflex |
{:.grid}

The genomic report reaches a clinician whose EPR did not place the genomic order. The reflex order
carries the pathology report as a prior result, so the original order placer can be identified, and the
report filed against the original pathology order. Whether genomics should also report to the clinician
directly is still open.

### BPMN

<img style="float:none;display:block;max-width:100%;padding:3px;" src="PlanDefinition-PathologyToGenomicsReflexLynch-bpmn.svg" alt="Pathology to Genomics Reflex: BPMN"/>
<br clear="all"/>
<p class="figureTitle">Pathology to Genomics Reflex: BPMN view of this PlanDefinition</p>

The same process as a BPMN 2.0 diagram, generated from this PlanDefinition: one lane per actor, a task per
action, and sequence flows from `relatedAction`. **Messages** are BPMN message events, drawn as an
envelope: filled where an action sends a message (the MessageDefinition it depends on, such as the O21
laboratory order or R01 report), hollow where an action waits for one. The order's status is signalled as `O51` (the FHIR `Task` status): **created** when the order is placed,
**accepted** or **rejected** when it is received, and **completed** only when the whole order is complete
(the final report). Receiving an order is a choice, an action group with `selectionBehavior` exactly-one,
drawn as a BPMN exclusive gateway (a diamond): accepted continues, rejected ends the process in a signal
end event. **Signals**, the specimen events,
are BPMN signal events, drawn as a triangle: filled where an action emits one (its HL7 Table 0003 code in
`action.code`, such as S41, and the resource it changes in `action.output`), hollow where an action waits
for one. A **data store** (a cylinder) shows where a record is persisted, named after the system it is written
to: an Order Placer generally writes its orders and reports to a single Electronic Patient Record (EPR),
and an Order Filler to a single Laboratory Information Management System (LIMS). Both ends keep a copy:
the sender and the receiver of an order (LAB-1, LAB-35), and the laboratory that creates a report and its
receiver (LAB-3, LAB-36). This is recorded as `action.output` ServiceRequest (the Order) or
DiagnosticReport (the Report). Download
[PlanDefinition-PathologyToGenomicsReflexLynch.bpmn](PlanDefinition-PathologyToGenomicsReflexLynch.bpmn)
to open it in a BPMN tool, such as bpmn.io or Camunda Modeler.
