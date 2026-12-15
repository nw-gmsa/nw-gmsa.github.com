This PlanDefinition describes a process model example: blood tests during a child's cancer treatment in
the North West, as the clinical teams describe the as-is process, mapped to IHE Laboratory Testing
Workflow (LTW) actors and transactions. It builds on
[Laboratory Order and Report (LAB-1 and LAB-3)](PlanDefinition-LaboratoryOrderAndReport.html).

| IHE LTW actor | Who |
|---|---|
| Order Placer | The Community Nurse or Paediatric Oncology Shared Care Unit (POSCU), which takes the sample and places the order |
| Order Filler | The laboratory |
| Order Result Tracker (to-be) | The Primary Treatment Centre (PTC), which requested the test; as-is, it receives the report by forwarding and a phone call |
{:.grid}

The steps that are phone calls or forwarding today are kept, as they happen, and their descriptions
say what they would become: the PTC receiving the report directly, and workflow events in place of the
phone calls.

### BPMN

<img style="float:none;display:block;max-width:100%;padding:3px;" src="PlanDefinition-NWChildrensCancerBloodTest-bpmn.svg" alt="NW Children's Cancer: Blood Tests During Treatment: BPMN"/>
<br clear="all"/>
<p class="figureTitle">NW Children's Cancer: Blood Tests During Treatment: BPMN view of this PlanDefinition</p>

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
DiagnosticReport (the Report). Download [PlanDefinition-NWChildrensCancerBloodTest.bpmn](PlanDefinition-NWChildrensCancerBloodTest.bpmn)
to open it in a BPMN tool, such as bpmn.io or Camunda Modeler.
