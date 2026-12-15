Instance:   SubContractedOrder
InstanceOf: PlanDefinition
Title:      "Sub-contracted Order (LAB-35 and LAB-36)"
Usage:      #definition

* name = "SubContractedOrder"
* status = #draft
* experimental = false
* type = http://terminology.hl7.org/CodeSystem/plan-definition-type#workflow-definition "Workflow Definition"
* description = """
Work sent to another laboratory: the laboratory that receives the order (the Requestor) sends the test,
or part of it, to another laboratory (the Subcontractor), as IHE Inter-Laboratory Workflow (ILW) LAB-35
and LAB-36. The Requestor's Filler Order Number becomes the sub-order's placer number; the Subcontractor
adds its own filler number and quotes both on its results. The Requestor reports to the Order Placer,
including the Subcontractor's results.
"""
* purpose = "Describes the process on the [Inter-Laboratory Workflow](ILW.html#sub-contract) page as a FHIR workflow definition."
* relatedArtifact[+].type = #documentation
* relatedArtifact[=].label = "IHE Inter-Laboratory Workflow (ILW)"
* relatedArtifact[=].url = "https://nw-gmsa.github.io/en/ILW.html#sub-orders-lab-35-and-lab-36"
* relatedArtifact[+].type = #depends-on
* relatedArtifact[=].label = "Laboratory Order and Report (LAB-1 and LAB-3)"
* relatedArtifact[=].resource = Canonical(LaboratoryOrderAndReport)

// 1. LAB-1: the original order, to laboratory A
* action[+].id = "lab-1"
* action[=].title = "Laboratory Order (LAB-1)"
* action[=].description = "The Order Placer orders the test from laboratory A, which gives it its Filler Order Number."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Order Placer (EPR or order comms)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Laboratory Order message (O21)"
* action[=].documentation[=].resource = Canonical(laboratory-order)

// 2. Laboratory A may do part of the work itself
* action[+].id = "requestor-test"
* action[=].title = "Perform part of the test (optional)"
* action[=].description = "Laboratory A may perform part of the test itself before sub-contracting the rest."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Requestor (Order Filler, laboratory A)"
* action[=].requiredBehavior = #could
* action[=].relatedAction[+].actionId = "accept-order"
* action[=].relatedAction[=].relationship = #after-end

// 3. LAB-35: the sub-order, to laboratory B
* action[+].id = "lab-35"
* action[=].title = "Sub-order (LAB-35)"
* action[=].description = """
Laboratory A sends the sub-order to laboratory B: a ServiceRequest with intent filler-order, based on the
original order, whose placer number is laboratory A's Filler Order Number. The specimen is shipped with
it, and laboratory B accepts or rejects the sub-order.
"""
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Requestor (Order Filler, laboratory A)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Sub-order message (O21)"
* action[=].documentation[=].resource = Canonical(laboratory-order)
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Acknowledgement"
* action[=].documentation[=].resource = Canonical(acknowledgement)
* action[=].relatedAction[+].actionId = "requestor-test"
* action[=].relatedAction[=].relationship = #after-end

// 4. Laboratory B performs the test and writes its report
* action[+].id = "subcontractor-test"
* action[=].title = "Perform the test and write the report"
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Subcontractor (Order Filler, laboratory B)"
* action[=].relatedAction[+].actionId = "accept-sub-order"
* action[=].relatedAction[=].relationship = #after-end

// 5. LAB-36: the results, back to laboratory A
* action[+].id = "lab-36"
* action[=].title = "Sub-order results (LAB-36)"
* action[=].description = "Laboratory B returns its results to laboratory A, quoting laboratory A's number and its own."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Subcontractor (Order Filler, laboratory B)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Results message (R01)"
* action[=].documentation[=].resource = Canonical(unsolicited-observation)
* action[=].relatedAction[+].actionId = "subcontractor-test"
* action[=].relatedAction[=].relationship = #after-end

// 6. LAB-3: laboratory A reports to the Order Placer
* action[+].id = "lab-3"
* action[=].title = "Laboratory Report (LAB-3)"
* action[=].description = "Laboratory A reports to the Order Placer in its own report, which includes laboratory B's results, quoting the Order Placer Number and its Filler Order Number."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Requestor (Order Filler, laboratory A)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Laboratory Report message (R01)"
* action[=].documentation[=].resource = Canonical(unsolicited-observation)
* action[=].relatedAction[+].actionId = "lab-36"
* action[=].relatedAction[=].relationship = #after-end

// 7. The Order Placer closes the loop
* action[+].id = "close-loop"
* action[=].title = "Close the loop"
* action[=].description = "The Order Placer matches the report to its own order. It deals only with laboratory A."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Order Placer (EPR)"
* action[=].relatedAction[+].actionId = "lab-3"
* action[=].relatedAction[=].relationship = #after-end

// Signals and messages (Chapter 9). A signal an action emits is its HL7 Table 0003 specimen event
// (action.code), with the resource it changes (action.output). A message an action sends is the
// MessageDefinition it depends on. A named-event trigger is what an action waits for: a signal, or a
// message named by its MessageDefinition label. Both ends keep a copy in their own repository: the
// sender and the receiver of an order (LAB-1, LAB-35) persist the Order, and the laboratory that
// creates a report persists it, as does the receiver of a report (LAB-3, LAB-36). This is
// action.output ServiceRequest (the Order) or DiagnosticReport (the Report)
* action[5].trigger[+].type = #named-event
* action[5].trigger[=].name = "Results message (R01)"
* action[6].trigger[+].type = #named-event
* action[6].trigger[=].name = "Laboratory Report message (R01)"
* action[5].output[+].type = #DiagnosticReport
* action[6].output[+].type = #DiagnosticReport
* action[0].output[+].type = #ServiceRequest
* action[2].output[+].type = #ServiceRequest
* action[3].output[+].type = #DiagnosticReport

// O51 Task status signals: created when the order is placed, accepted or rejected when it is
// received (a choice: rejected stops the process), completed when the whole order is complete (the
// final report; an order may have several reports)
* action[7].id = "accept-order"
* action[7].title = "Accept or reject the order"
* action[7].description = "The order is received and persisted. It is accepted (O51 Task accepted) and the process continues, or rejected (O51 Task rejected) and the process stops."
* action[7].participant[+].type = #device
* action[7].participant[=].role.text = "Requestor (laboratory A)"
* action[7].trigger[+].type = #named-event
* action[7].trigger[=].name = "Laboratory Order message (O21)"
* action[7].output[+].type = #ServiceRequest
* action[7].relatedAction[+].actionId = "lab-1"
* action[7].relatedAction[=].relationship = #after-end
* action[7].selectionBehavior = #exactly-one
* action[7].action[+].id = "accept-order-accepted"
* action[7].action[=].title = "Accept the order"
* action[7].action[=].description = "The order is accepted, and the process continues."
* action[7].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[7].action[=].code[=].text = "Task accepted"
* action[7].action[=].output[+].type = #Task
* action[7].action[+].id = "accept-order-rejected"
* action[7].action[=].title = "Reject the order"
* action[7].action[=].description = "The order is rejected, and the process stops."
* action[7].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[7].action[=].code[=].text = "Task rejected"
* action[7].action[=].output[+].type = #Task
* action[8].id = "accept-sub-order"
* action[8].title = "Accept or reject the sub-order"
* action[8].description = "The sub-order is received and persisted. It is accepted (O51 Task accepted) and the process continues, or rejected (O51 Task rejected) and the process stops."
* action[8].participant[+].type = #device
* action[8].participant[=].role.text = "Subcontractor (laboratory B)"
* action[8].trigger[+].type = #named-event
* action[8].trigger[=].name = "Sub-order message (O21)"
* action[8].output[+].type = #ServiceRequest
* action[8].relatedAction[+].actionId = "lab-35"
* action[8].relatedAction[=].relationship = #after-end
* action[8].selectionBehavior = #exactly-one
* action[8].action[+].id = "accept-sub-order-accepted"
* action[8].action[=].title = "Accept the sub-order"
* action[8].action[=].description = "The sub-order is accepted, and the process continues."
* action[8].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[8].action[=].code[=].text = "Task accepted"
* action[8].action[=].output[+].type = #Task
* action[8].action[+].id = "accept-sub-order-rejected"
* action[8].action[=].title = "Reject the sub-order"
* action[8].action[=].description = "The sub-order is rejected, and the process stops."
* action[8].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[8].action[=].code[=].text = "Task rejected"
* action[8].action[=].output[+].type = #Task
* action[0].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[0].code[=].text = "Task created"
* action[0].output[+].type = #Task
* action[2].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[2].code[=].text = "Task created"
* action[2].output[+].type = #Task
* action[4].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[4].code[=].text = "Task completed"
* action[4].output[+].type = #Task
* action[5].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[5].code[=].text = "Task completed"
* action[5].output[+].type = #Task
