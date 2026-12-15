Instance:   LaboratoryOrderAndReport
InstanceOf: PlanDefinition
Title:      "Laboratory Order and Report (LAB-1 and LAB-3)"
Usage:      #definition

* name = "LaboratoryOrderAndReport"
* status = #draft
* experimental = false
* type = http://terminology.hl7.org/CodeSystem/plan-definition-type#workflow-definition "Workflow Definition"
* description = """
The closed loop of a diagnostic test, as IHE Laboratory Testing Workflow (LTW) LAB-1 and LAB-3: the
Order Placer sends the laboratory order to the Order Filler, the laboratory performs the test, and the
laboratory report comes back to the Order Placer, matched to the original order by the Order Placer
Number. Variations, such as an updated order or an order entered directly on the Order Filler, are out
of scope.
"""
* purpose = "Describes the process on the [Laboratory Testing Workflow](LTW.html#laboratory-order-and-report-lab-1-and-lab-3) page as a FHIR workflow definition."
* relatedArtifact[+].type = #documentation
* relatedArtifact[=].label = "IHE Laboratory Testing Workflow (LTW)"
* relatedArtifact[=].url = "https://wiki.ihe.net/index.php/Laboratory_Testing_Workflow"
* relatedArtifact[+].type = #documentation
* relatedArtifact[=].label = "Laboratory Order and Report (LAB-1 and LAB-3)"
* relatedArtifact[=].url = "https://nw-gmsa.github.io/en/LTW.html#laboratory-order-and-report-lab-1-and-lab-3"
* relatedArtifact[+].type = #documentation
* relatedArtifact[=].label = "Example scenario: Genomic Test Order"
* relatedArtifact[=].resource = Canonical(GenomicTestOrderProcess)

// 1. LAB-1 Laboratory Order: Order Placer to Order Filler
* action[+].id = "lab-1"
* action[=].title = "Laboratory Order (LAB-1)"
* action[=].description = "The Order Placer creates the order and sends it to the Order Filler. The specimen is collected and shipped to the laboratory."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Order Placer (EPR or order comms)"

* action[=].action[+].id = "complete-order-form"
* action[=].action[=].title = "Complete the order entry form"
* action[=].action[=].description = "The clinician selects and completes the order entry form; the form is pre-populated from the EPR."
* action[=].action[=].participant[+].type = #practitioner
* action[=].action[=].participant[=].role.text = "Order Placer (clinician)"
* action[=].action[=].definitionCanonical = Canonical(GenomicTestOrder)

* action[=].action[+].id = "send-order"
* action[=].action[=].title = "Send the laboratory order (LAB-1)"
* action[=].action[=].description = "The form data is extracted and the order is sent to the Order Filler as HL7 v2 OML_O21 or a FHIR Message O21."
* action[=].action[=].participant[+].type = #device
* action[=].action[=].participant[=].role.text = "Order Placer"
* action[=].action[=].documentation[+].type = #depends-on
* action[=].action[=].documentation[=].label = "Laboratory Order message (O21)"
* action[=].action[=].documentation[=].resource = Canonical(laboratory-order)
* action[=].action[=].relatedAction[+].actionId = "complete-order-form"
* action[=].action[=].relatedAction[=].relationship = #after-end

* action[=].action[+].id = "collect-specimen"
* action[=].action[=].title = "Collect the specimen"
* action[=].action[=].description = "The clinician or nurse collects the specimen, labelled with the order."
* action[=].action[=].participant[+].type = #practitioner
* action[=].action[=].participant[=].role.text = "Specimen collection (clinician or nurse)"
* action[=].action[=].relatedAction[+].actionId = "complete-order-form"
* action[=].action[=].relatedAction[=].relationship = #after-end

* action[=].action[+].id = "ship-specimen"
* action[=].action[=].title = "Ship the specimen to the laboratory"
* action[=].action[=].participant[+].type = #practitioner
* action[=].action[=].participant[=].role.text = "Specimen collection (clinician or nurse)"
* action[=].action[=].relatedAction[+].actionId = "collect-specimen"
* action[=].action[=].relatedAction[=].relationship = #after-end

// 2. The Order Filler accepts or rejects the order
* action[+].id = "accept-order"
* action[=].title = "Accept or reject the order"
* action[=].description = "The Order Filler accepts or rejects the order, quoting the Order Placer Number, and tells the Order Placer."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Order Filler (laboratory LIMS)"
* action[=].relatedAction[+].actionId = "send-order"
* action[=].relatedAction[=].relationship = #after-end
* action[=].selectionBehavior = #exactly-one
* action[=].action[+].id = "accept-order-accepted"
* action[=].action[=].title = "Accept the order"
* action[=].action[=].description = "The order is accepted, and the process continues."
* action[=].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[=].action[=].code[=].text = "Task accepted"
* action[=].action[=].output[+].type = #Task
* action[=].action[+].id = "accept-order-rejected"
* action[=].action[=].title = "Reject the order"
* action[=].action[=].description = "The order is rejected, and the process stops."
* action[=].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[=].action[=].code[=].text = "Task rejected"
* action[=].action[=].output[+].type = #Task

// 3. The laboratory performs the test
* action[+].id = "perform-test"
* action[=].title = "Perform the test"
* action[=].description = "Once the order is accepted and the specimen has arrived (S42), the laboratory performs the test."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Order Filler (laboratory LIMS)"
* action[=].relatedAction[+].actionId = "accept-order"
* action[=].relatedAction[=].relationship = #after-end
* action[=].relatedAction[+].actionId = "ship-specimen"
* action[=].relatedAction[=].relationship = #after-end
* action[=].trigger[+].type = #named-event
* action[=].trigger[=].name = "S42 Specimen arrived"

// 4. The report is written: preliminary (optional), then final
* action[+].id = "write-report"
* action[=].title = "Write the report"
* action[=].description = "The laboratory writes the report. A preliminary report may be sent before the final, attested report."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Order Filler (clinical scientist)"
* action[=].relatedAction[+].actionId = "perform-test"
* action[=].relatedAction[=].relationship = #after-end

// 5. LAB-3 Laboratory Report: Order Filler to Order Placer
* action[+].id = "lab-3"
* action[=].title = "Laboratory Report (LAB-3)"
* action[=].description = "The Order Filler sends the report to the Order Placer as HL7 v2 ORU_R01 or a FHIR Message R01, quoting the Order Placer Number."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Order Filler (laboratory LIMS)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Laboratory Report message (R01)"
* action[=].documentation[=].resource = Canonical(unsolicited-observation)
* action[=].relatedAction[+].actionId = "write-report"
* action[=].relatedAction[=].relationship = #after-end

// 6. The Order Placer closes the loop
* action[+].id = "close-loop"
* action[=].title = "Close the loop"
* action[=].description = "The Order Placer matches the report to the original order by the Order Placer Number, and the requesting clinician reviews it."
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
* action[0].action[2].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#S39
* action[0].action[2].code[=].text = "Specimen collected"
* action[0].action[2].output[+].type = #Specimen
* action[0].action[3].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#S41
* action[0].action[3].code[=].text = "Specimen departed"
* action[0].action[3].output[+].type = #Task
* action[1].trigger[+].type = #named-event
* action[1].trigger[=].name = "Laboratory Order message (O21)"
* action[5].trigger[+].type = #named-event
* action[5].trigger[=].name = "Laboratory Report message (R01)"
* action[1].output[+].type = #ServiceRequest
* action[5].output[+].type = #DiagnosticReport
* action[0].action[1].output[+].type = #ServiceRequest
* action[3].output[+].type = #DiagnosticReport

// O51 Task status signals: created when the order is placed, accepted or rejected when it is
// received (a choice: rejected stops the process), completed when the whole order is complete (the
// final report; an order may have several reports)
* action[0].action[1].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[0].action[1].code[=].text = "Task created"
* action[0].action[1].output[+].type = #Task
* action[4].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[4].code[=].text = "Task completed"
* action[4].output[+].type = #Task
