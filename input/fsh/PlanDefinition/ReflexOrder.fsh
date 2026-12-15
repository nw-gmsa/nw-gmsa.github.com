Instance:   ReflexOrder
InstanceOf: PlanDefinition
Title:      "Reflex Order (LAB-35 and LAB-36)"
Usage:      #definition

* name = "ReflexOrder"
* status = #draft
* experimental = false
* type = http://terminology.hl7.org/CodeSystem/plan-definition-type#workflow-definition "Workflow Definition"
* description = """
An order the laboratory raises itself: a result needs following up, such as a tumour biopsy that needs a
genomic panel, and the laboratory (the Requestor) orders the further test from another laboratory (the
Subcontractor) without waiting for the Order Placer to ask. For that order the laboratory becomes the
Order Placer. Sent to another laboratory, the reflex order is an IHE Inter-Laboratory Workflow (ILW)
sub-order, LAB-35 and LAB-36. The laboratory's Filler Order Number holds the chain together: the reflex
report quotes it, so the original Order Placer can link a report it never ordered to its own order.
"""
* purpose = "Describes the process on the [Inter-Laboratory Workflow](ILW.html#reflex-order) page as a FHIR workflow definition."
* relatedArtifact[+].type = #documentation
* relatedArtifact[=].label = "IHE Inter-Laboratory Workflow (ILW): Reflex Order"
* relatedArtifact[=].url = "https://nw-gmsa.github.io/en/ILW.html#reflex-order"
* relatedArtifact[+].type = #depends-on
* relatedArtifact[=].label = "Laboratory Order and Report (LAB-1 and LAB-3)"
* relatedArtifact[=].resource = Canonical(LaboratoryOrderAndReport)

// 1. LAB-1: the original order, to the first laboratory (e.g. pathology)
* action[+].id = "lab-1"
* action[=].title = "Laboratory Order (LAB-1)"
* action[=].description = "The Order Placer orders a test, such as a biopsy, from the first laboratory (for example pathology), which gives it its Filler Order Number."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Order Placer (EPR or order comms)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Laboratory Order message (O21)"
* action[=].documentation[=].resource = Canonical(laboratory-order)

// 2. The first laboratory performs its test; a result needs following up
* action[+].id = "requestor-test"
* action[=].title = "Perform the test"
* action[=].description = "The first laboratory performs its test. The result needs following up, for example with a genomic panel."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Requestor (Order Filler, e.g. pathology laboratory)"
* action[=].relatedAction[+].actionId = "accept-order"
* action[=].relatedAction[=].relationship = #after-end

// 3. LAB-3: the first laboratory reports its own result
* action[+].id = "lab-3-first"
* action[=].title = "Laboratory Report (LAB-3)"
* action[=].description = "The first laboratory reports its own result to the Order Placer."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Requestor (Order Filler, e.g. pathology laboratory)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Laboratory Report message (R01)"
* action[=].documentation[=].resource = Canonical(unsolicited-observation)
* action[=].relatedAction[+].actionId = "requestor-test"
* action[=].relatedAction[=].relationship = #after-end

// 4. LAB-35: the reflex order, to the second laboratory (e.g. genomics)
* action[+].id = "lab-35"
* action[=].title = "Reflex order (LAB-35)"
* action[=].description = """
The first laboratory, now acting as Order Placer, sends the reflex order to the second laboratory: a
ServiceRequest with intent reflex-order, based on the original order (ServiceRequest.basedOn) and
quoting the first laboratory's Filler Order Number. The specimen is shipped with it.
"""
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Requestor (Order Filler, e.g. pathology laboratory)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Reflex order message (O21)"
* action[=].documentation[=].resource = Canonical(laboratory-order)
* action[=].relatedAction[+].actionId = "lab-3-first"
* action[=].relatedAction[=].relationship = #after-end

// 5. The second laboratory performs the test and writes its report
* action[+].id = "subcontractor-test"
* action[=].title = "Perform the reflex test and write the report"
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Subcontractor (Order Filler, e.g. genomics laboratory)"
* action[=].relatedAction[+].actionId = "accept-reflex-order"
* action[=].relatedAction[=].relationship = #after-end

// 6. LAB-36: the reflex report, back to the first laboratory
* action[+].id = "lab-36"
* action[=].title = "Reflex report (LAB-36)"
* action[=].description = "The second laboratory returns its report to the first laboratory, quoting the first laboratory's Filler Order Number."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Subcontractor (Order Filler, e.g. genomics laboratory)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Report message (R01)"
* action[=].documentation[=].resource = Canonical(unsolicited-observation)
* action[=].relatedAction[+].actionId = "subcontractor-test"
* action[=].relatedAction[=].relationship = #after-end

// 7. LAB-3: the reflex report reaches the Order Placer
* action[+].id = "lab-3-reflex"
* action[=].title = "Reflex report to the Order Placer (LAB-3)"
* action[=].description = "The reflex report reaches the original Order Placer as a report of its own, quoting the original order and the first laboratory's Filler Order Number."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Requestor (Order Filler, e.g. pathology laboratory)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Laboratory Report message (R01)"
* action[=].documentation[=].resource = Canonical(unsolicited-observation)
* action[=].relatedAction[+].actionId = "lab-36"
* action[=].relatedAction[=].relationship = #after-end

// 8. The Order Placer links the reflex report to its own order
* action[+].id = "close-loop"
* action[=].title = "Close the loop"
* action[=].description = "The Order Placer links the reflex report, which it never ordered, to its own order through the first laboratory's Filler Order Number."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Order Placer (EPR)"
* action[=].relatedAction[+].actionId = "lab-3-reflex"
* action[=].relatedAction[=].relationship = #after-end

// Signals and messages (Chapter 9). A signal an action emits is its HL7 Table 0003 specimen event
// (action.code), with the resource it changes (action.output). A message an action sends is the
// MessageDefinition it depends on. A named-event trigger is what an action waits for: a signal, or a
// message named by its MessageDefinition label. Both ends keep a copy in their own repository: the
// sender and the receiver of an order (LAB-1, LAB-35) persist the Order, and the laboratory that
// creates a report persists it, as does the receiver of a report (LAB-3, LAB-36). This is
// action.output ServiceRequest (the Order) or DiagnosticReport (the Report)
* action[6].trigger[+].type = #named-event
* action[6].trigger[=].name = "Report message (R01)"
* action[7].trigger[+].type = #named-event
* action[7].trigger[=].name = "Laboratory Report message (R01)"
* action[6].output[+].type = #DiagnosticReport
* action[7].output[+].type = #DiagnosticReport
* action[0].output[+].type = #ServiceRequest
* action[2].output[+].type = #DiagnosticReport
* action[3].output[+].type = #ServiceRequest
* action[4].output[+].type = #DiagnosticReport

// O51 Task status signals: created when the order is placed, accepted or rejected when it is
// received (a choice: rejected stops the process), completed when the whole order is complete (the
// final report; an order may have several reports)
* action[8].id = "accept-order"
* action[8].title = "Accept or reject the order"
* action[8].description = "The order is received and persisted. It is accepted (O51 Task accepted) and the process continues, or rejected (O51 Task rejected) and the process stops."
* action[8].participant[+].type = #device
* action[8].participant[=].role.text = "Requestor (e.g. pathology)"
* action[8].trigger[+].type = #named-event
* action[8].trigger[=].name = "Laboratory Order message (O21)"
* action[8].output[+].type = #ServiceRequest
* action[8].relatedAction[+].actionId = "lab-1"
* action[8].relatedAction[=].relationship = #after-end
* action[8].selectionBehavior = #exactly-one
* action[8].action[+].id = "accept-order-accepted"
* action[8].action[=].title = "Accept the order"
* action[8].action[=].description = "The order is accepted, and the process continues."
* action[8].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[8].action[=].code[=].text = "Task accepted"
* action[8].action[=].output[+].type = #Task
* action[8].action[+].id = "accept-order-rejected"
* action[8].action[=].title = "Reject the order"
* action[8].action[=].description = "The order is rejected, and the process stops."
* action[8].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[8].action[=].code[=].text = "Task rejected"
* action[8].action[=].output[+].type = #Task
* action[9].id = "accept-reflex-order"
* action[9].title = "Accept or reject the reflex order"
* action[9].description = "The reflex order is received and persisted. It is accepted (O51 Task accepted) and the process continues, or rejected (O51 Task rejected) and the process stops."
* action[9].participant[+].type = #device
* action[9].participant[=].role.text = "Subcontractor (e.g. genomics)"
* action[9].trigger[+].type = #named-event
* action[9].trigger[=].name = "Reflex order message (O21)"
* action[9].output[+].type = #ServiceRequest
* action[9].relatedAction[+].actionId = "lab-35"
* action[9].relatedAction[=].relationship = #after-end
* action[9].selectionBehavior = #exactly-one
* action[9].action[+].id = "accept-reflex-order-accepted"
* action[9].action[=].title = "Accept the reflex order"
* action[9].action[=].description = "The reflex order is accepted, and the process continues."
* action[9].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[9].action[=].code[=].text = "Task accepted"
* action[9].action[=].output[+].type = #Task
* action[9].action[+].id = "accept-reflex-order-rejected"
* action[9].action[=].title = "Reject the reflex order"
* action[9].action[=].description = "The reflex order is rejected, and the process stops."
* action[9].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[9].action[=].code[=].text = "Task rejected"
* action[9].action[=].output[+].type = #Task
* action[0].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[0].code[=].text = "Task created"
* action[0].output[+].type = #Task
* action[3].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[3].code[=].text = "Task created"
* action[3].output[+].type = #Task
* action[5].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[5].code[=].text = "Task completed"
* action[5].output[+].type = #Task
* action[6].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[6].code[=].text = "Task completed"
* action[6].output[+].type = #Task
