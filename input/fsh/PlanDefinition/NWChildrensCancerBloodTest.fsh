Instance:   NWChildrensCancerBloodTest
InstanceOf: PlanDefinition
Title:      "NW Children's Cancer: Blood Tests During Treatment (as-is)"
Usage:      #definition

* name = "NWChildrensCancerBloodTest"
* status = #draft
* experimental = false
* type = http://terminology.hl7.org/CodeSystem/plan-definition-type#workflow-definition "Workflow Definition"
* description = """
The as-is process for blood tests during a child's cancer treatment in the North West. A Primary
Treatment Centre (PTC) treats the child, with care closer to home from a Community Nurse or a Paediatric
Oncology Shared Care Unit (POSCU). Mapped to IHE Laboratory Testing Workflow (LTW): the Community Nurse
or POSCU is the Order Placer, the laboratory is the Order Filler, and the PTC, which requested the test,
receives the report today by forwarding and a phone call. This is a pathology example; genomic tests
follow a similar pattern.
"""
* purpose = "A process model example: the steps as the clinical teams describe them, mapped to IHE LTW actors and transactions."
* relatedArtifact[+].type = #depends-on
* relatedArtifact[=].label = "Laboratory Order and Report (LAB-1 and LAB-3)"
* relatedArtifact[=].resource = Canonical(LaboratoryOrderAndReport)

* action[+].id = "request-test"
* action[=].title = "Request the blood test"
* action[=].description = "The PTC clinician requests a blood test, by phone or email to the Community Nurse or POSCU."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Primary Treatment Centre (clinician)"

* action[+].id = "take-sample"
* action[=].title = "Take the blood sample"
* action[=].description = "The Community Nurse or POSCU takes the blood sample and documents the specimen details."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Community Nurse or POSCU"
* action[=].relatedAction[+].actionId = "request-test"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "lab-1"
* action[=].title = "Send the laboratory order (LAB-1)"
* action[=].description = "The Community Nurse or POSCU, as Order Placer, creates the laboratory order and sends it to the laboratory."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Community Nurse or POSCU (Order Placer)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Laboratory Order message (O21)"
* action[=].documentation[=].resource = Canonical(laboratory-order)
* action[=].relatedAction[+].actionId = "take-sample"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "perform-test"
* action[=].title = "Perform the test"
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Laboratory (Order Filler)"
* action[=].relatedAction[+].actionId = "accept-order"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "write-report"
* action[=].title = "Write the report"
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Laboratory (Order Filler)"
* action[=].relatedAction[+].actionId = "perform-test"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "lab-3"
* action[=].title = "Send the report (LAB-3)"
* action[=].description = "The laboratory sends the report to the Community Nurse or POSCU, the Order Placer."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Laboratory (Order Filler)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Laboratory Report message (R01)"
* action[=].documentation[=].resource = Canonical(unsolicited-observation)
* action[=].relatedAction[+].actionId = "write-report"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "forward-report"
* action[=].title = "Forward the report to the PTC"
* action[=].description = "As-is: the Community Nurse or POSCU forwards the report to the PTC, by email. To-be: the PTC would receive the report directly, as an Order Result Tracker (a copy recipient, HL7 v2 OBR-28)."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Community Nurse or POSCU"
* action[=].relatedAction[+].actionId = "lab-3"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "confirm-by-phone"
* action[=].title = "Phone the PTC to confirm"
* action[=].description = "As-is: the Community Nurse or POSCU phones the PTC to say the results have been sent, and to confirm they have arrived. To-be: a workflow event (results sent, results received)."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Community Nurse or POSCU"
* action[=].relatedAction[+].actionId = "forward-report"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "view-results"
* action[=].title = "View the results"
* action[=].description = "The PTC views the results. If they can't be read, usually because of a defective message, the PTC phones the Community Nurse or POSCU, who sends them again in another format."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Primary Treatment Centre (clinician)"
* action[=].relatedAction[+].actionId = "confirm-by-phone"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "change-prescription"
* action[=].title = "Change the prescription (if needed)"
* action[=].description = "The PTC may change the child's prescription on the regimen, or recall the child for more tests."
* action[=].requiredBehavior = #could
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Primary Treatment Centre (clinician)"
* action[=].relatedAction[+].actionId = "view-results"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "notify-change"
* action[=].title = "Notify the POSCU of the change"
* action[=].description = "If the prescription changes, the PTC must tell the POSCU. To-be: a treatment event."
* action[=].requiredBehavior = #could
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Primary Treatment Centre (clinician)"
* action[=].relatedAction[+].actionId = "change-prescription"
* action[=].relatedAction[=].relationship = #after-end

// Signals and messages (Chapter 9). A signal an action emits is its HL7 Table 0003 specimen event
// (action.code), with the resource it changes (action.output). A message an action sends is the
// MessageDefinition it depends on. A named-event trigger is what an action waits for: a signal, or a
// message named by its MessageDefinition label. Both ends keep a copy in their own repository: the
// sender and the receiver of an order (LAB-1, LAB-35) persist the Order, and the laboratory that
// creates a report persists it, as does the receiver of a report (LAB-3, LAB-36). This is
// action.output ServiceRequest (the Order) or DiagnosticReport (the Report)
* action[1].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#S39
* action[1].code[=].text = "Specimen collected"
* action[1].output[+].type = #Specimen
* action[6].trigger[+].type = #named-event
* action[6].trigger[=].name = "Laboratory Report message (R01)"
* action[6].output[+].type = #DiagnosticReport
* action[2].output[+].type = #ServiceRequest
* action[4].output[+].type = #DiagnosticReport

// O51 Task status signals: created when the order is placed, accepted or rejected when it is
// received (a choice: rejected stops the process), completed when the whole order is complete (the
// final report; an order may have several reports)
* action[11].id = "accept-order"
* action[11].title = "Accept or reject the order"
* action[11].description = "The order is received and persisted. It is accepted (O51 Task accepted) and the process continues, or rejected (O51 Task rejected) and the process stops."
* action[11].participant[+].type = #device
* action[11].participant[=].role.text = "Laboratory (Order Filler)"
* action[11].trigger[+].type = #named-event
* action[11].trigger[=].name = "Laboratory Order message (O21)"
* action[11].output[+].type = #ServiceRequest
* action[11].relatedAction[+].actionId = "lab-1"
* action[11].relatedAction[=].relationship = #after-end
* action[11].selectionBehavior = #exactly-one
* action[11].action[+].id = "accept-order-accepted"
* action[11].action[=].title = "Accept the order"
* action[11].action[=].description = "The order is accepted, and the process continues."
* action[11].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[11].action[=].code[=].text = "Task accepted"
* action[11].action[=].output[+].type = #Task
* action[11].action[+].id = "accept-order-rejected"
* action[11].action[=].title = "Reject the order"
* action[11].action[=].description = "The order is rejected, and the process stops."
* action[11].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[11].action[=].code[=].text = "Task rejected"
* action[11].action[=].output[+].type = #Task
* action[2].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[2].code[=].text = "Task created"
* action[2].output[+].type = #Task
* action[5].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[5].code[=].text = "Task completed"
* action[5].output[+].type = #Task
