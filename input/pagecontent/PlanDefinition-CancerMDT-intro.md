<div class="alert alert-warning" role="alert">
<b>Draft:</b> put together from the Diagnostics Interoperability Handbook, not yet from a description by
the clinical teams. The steps need to be confirmed with an MDT.
</div>

This PlanDefinition describes where three closed loops meet: staging imaging, pathology and genomics, each
ordered for one suspected cancer, and brought together for the Multi-Disciplinary Team (MDT).

| Action | Participant | Message |
|---|---|---|
| Order imaging, pathology and genomics | Hospital (Order Placer, Trust EPR) | Imaging order (O19, IHE Radiology RAD-2; no MessageDefinition here yet), [Laboratory Order (O21)](MessageDefinition-laboratory-order.html) |
| Staging imaging and report | Radiology (RIS) | Imaging report, [R01](MessageDefinition-unsolicited-observation.html) |
| Histopathology and report | Pathology (LIMS) | [Laboratory Report (R01)](MessageDefinition-unsolicited-observation.html), LAB-3 |
| Genomic test and report | Genomics (LIMS) | [Laboratory Report (R01)](MessageDefinition-unsolicited-observation.html), LAB-3; through pathology for a [reflex](PlanDefinition-PathologyToGenomicsReflexLynch.html) |
| Reports received | Hospital (Trust EPR) | receives and persists each report |
| Prepare the case, MDT discussion, record the outcome | MDT | |
| Send the outcome | MDT system | [Document (T02)](MessageDefinition-original-document.html), today a PDF in MDM_T02 |
| MDT outcome received | GP and treating team | |
{:.grid}

The MDT placed none of the orders, so no report is addressed to it: it has to find the reports. Today the
MDT coordinator gathers them by hand. If each order and report carries the same spell number, they can be
gathered for the episode automatically. The MDT outcome should reference the imaging and laboratory
reports, not copy them.

### BPMN

<img style="float:none;display:block;max-width:100%;padding:3px;" src="PlanDefinition-CancerMDT-bpmn.svg" alt="Cancer MDT: BPMN"/>
<br clear="all"/>
<p class="figureTitle">Cancer MDT: BPMN view of this PlanDefinition</p>

The same process as a BPMN 2.0 diagram, generated from this PlanDefinition: one lane per actor, a task per
action, and sequence flows from `relatedAction`. **Messages** are BPMN message events, drawn as an
envelope: filled where an action sends a message, hollow where an action waits for one. The order's status is signalled as `O51` (the FHIR `Task` status): **created** when the order is placed,
**accepted** or **rejected** when it is received, and **completed** only when the whole order is complete
(the final report). Receiving an order is a choice, an action group with `selectionBehavior` exactly-one,
drawn as a BPMN exclusive gateway (a diamond): accepted continues, rejected ends the process in a signal
end event. **Signals** are
BPMN signal events, drawn as a triangle: filled where an action emits one (its HL7 Table 0003 code in
`action.code`), hollow where an action waits for one (a `named-event` `action.trigger`). A **data store** (a cylinder) shows where a record is persisted, named after the system it is written
to (EPR for an Order Placer, LIMS for an Order Filler), recorded as `action.output`. Download [PlanDefinition-CancerMDT.bpmn](PlanDefinition-CancerMDT.bpmn)
to open it in a BPMN tool, such as bpmn.io or Camunda Modeler.
