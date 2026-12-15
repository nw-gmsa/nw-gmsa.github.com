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
action, and sequence flows from `relatedAction`. Download [PlanDefinition-NWChildrensCancerBloodTest.bpmn](PlanDefinition-NWChildrensCancerBloodTest.bpmn)
to open it in a BPMN tool, such as bpmn.io or Camunda Modeler.
