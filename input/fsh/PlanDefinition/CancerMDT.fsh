Instance:   CancerMDT
InstanceOf: PlanDefinition
Title:      "Cancer MDT: Imaging, Pathology and Genomic Reports Together (draft)"
Usage:      #definition

* name = "CancerMDT"
* status = #draft
* experimental = true
* type = http://terminology.hl7.org/CodeSystem/plan-definition-type#workflow-definition "Workflow Definition"
* description = """
Draft, to be confirmed with an MDT. A suspected cancer leads the hospital to order staging imaging,
pathology and genomic testing. Each service persists its order and the report it creates, and sends
the report back to the hospital EPR, which persists it: three closed loops for one episode. The
Multi-Disciplinary Team (MDT) placed none of the orders: the MDT coordinator gathers the reports from
the EPR, today largely by hand, linked by the spell number. The MDT discusses the patient, records the
outcome (diagnosis, stage, treatment intent and plan), and the outcome is sent to the GP and the
treating team, today usually as a PDF in an HL7 v2 MDM_T02 message. The genomic test is often a reflex
from pathology (see PathologyToGenomicsReflexLynch) rather than a hospital order.
"""
* purpose = "A process model example, drafted from the Diagnostics Interoperability Handbook, where imaging, pathology and genomic loops meet."
* relatedArtifact[+].type = #depends-on
* relatedArtifact[=].label = "Laboratory Order and Report (LAB-1 and LAB-3)"
* relatedArtifact[=].resource = Canonical(LaboratoryOrderAndReport)
* relatedArtifact[+].type = #documentation
* relatedArtifact[=].label = "Pathology to Genomics Reflex"
* relatedArtifact[=].resource = Canonical(PathologyToGenomicsReflexLynch)

* action[+].id = "order-tests"
* action[=].title = "Order imaging, pathology and genomics"
* action[=].description = "A suspected cancer: the hospital orders staging imaging (IHE Radiology RAD-2, HL7 v2 OMG_O19), pathology and genomic testing (IHE LTW LAB-1). Each order carries the same spell number."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Hospital (Order Placer, Trust EPR)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Imaging Order message (O19)"
* action[=].documentation[=].url = "https://profiles.ihe.net/RAD/TF/Volume2/RAD-2.html"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Laboratory Order message (O21)"
* action[=].documentation[=].resource = Canonical(laboratory-order)

* action[+].id = "imaging"
* action[=].title = "Staging imaging and report"
* action[=].description = "Radiology performs the staging imaging, such as CT, MRI or PET-CT, and a radiologist writes the imaging report."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Radiology (Order Filler, RIS)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Imaging Report message (R01)"
* action[=].documentation[=].resource = Canonical(unsolicited-observation)
* action[=].relatedAction[+].actionId = "accept-imaging-order"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "pathology"
* action[=].title = "Histopathology and report"
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Pathology (Order Filler, LIMS)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Laboratory Report message (R01)"
* action[=].documentation[=].resource = Canonical(unsolicited-observation)
* action[=].relatedAction[+].actionId = "accept-pathology-order"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "genomics"
* action[=].title = "Genomic test and report"
* action[=].description = "Genomics performs the test and writes the report. For a reflex from pathology, the report comes back through pathology (LAB-36, then LAB-3)."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Genomics (Order Filler, LIMS)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Laboratory Report message (R01)"
* action[=].documentation[=].resource = Canonical(unsolicited-observation)
* action[=].relatedAction[+].actionId = "accept-genomic-order"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "reports-received"
* action[=].title = "Reports received"
* action[=].description = "The hospital EPR receives the imaging, pathology and genomic reports, each from its own closed loop, files each against its order, and persists it."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Hospital (Trust EPR)"
* action[=].relatedAction[+].actionId = "imaging"
* action[=].relatedAction[=].relationship = #after-end
* action[=].relatedAction[+].actionId = "pathology"
* action[=].relatedAction[=].relationship = #after-end
* action[=].relatedAction[+].actionId = "genomics"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "prepare-case"
* action[=].title = "Prepare the case: list, gather reports"
* action[=].description = "The MDT coordinator lists the patient for discussion and gathers the reports from the EPR. Today this is largely by hand: someone works out which reports belong to this episode, using the spell number where it is carried."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "MDT (coordinator, MDT system)"
* action[=].relatedAction[+].actionId = "reports-received"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "discuss"
* action[=].title = "MDT discussion"
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "MDT (clinicians)"
* action[=].relatedAction[+].actionId = "prepare-case"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "record-outcome"
* action[=].title = "Record the outcome"
* action[=].description = "The MDT records the outcome: diagnosis, stage, performance status, treatment intent and the recommended plan, which may become a care plan. The outcome should reference the imaging and laboratory reports, not copy them."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "MDT (MDT system)"
* action[=].relatedAction[+].actionId = "discuss"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "send-outcome"
* action[=].title = "Send the outcome to the GP and treating team"
* action[=].description = "Today usually a PDF in an HL7 v2 MDM_T02 message."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "MDT (MDT system)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "MDT outcome document message (T02)"
* action[=].documentation[=].resource = Canonical(original-document)
* action[=].relatedAction[+].actionId = "record-outcome"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "outcome-received"
* action[=].title = "MDT outcome received"
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "GP and treating team (GP system, Trust EPR)"
* action[=].relatedAction[+].actionId = "send-outcome"
* action[=].relatedAction[=].relationship = #after-end

// Signals and messages (Chapter 9). A message an action sends is the MessageDefinition it depends on
// (or, for the imaging order, a message with no MessageDefinition in this guide yet). A named-event
// trigger is what an action waits for, named by the message label. Both ends keep a copy in their own
// repository, as action.output: ServiceRequest (the Order), DiagnosticReport (the Report) or
// Composition (the MDT outcome document)
* action[0].output[+].type = #ServiceRequest
* action[1].output[+].type = #DiagnosticReport
* action[2].output[+].type = #DiagnosticReport
* action[3].output[+].type = #DiagnosticReport
* action[4].trigger[+].type = #named-event
* action[4].trigger[=].name = "Imaging Report message (R01)"
* action[4].trigger[+].type = #named-event
* action[4].trigger[=].name = "Laboratory Report message (R01)"
* action[4].output[+].type = #DiagnosticReport
* action[7].output[+].type = #Composition
* action[9].trigger[+].type = #named-event
* action[9].trigger[=].name = "MDT outcome document message (T02)"
* action[9].output[+].type = #Composition

// O51 Task status signals: created when the order is placed, accepted or rejected when it is
// received (a choice: rejected stops the process), completed when the whole order is complete (the
// final report; an order may have several reports)
* action[10].id = "accept-imaging-order"
* action[10].title = "Accept or reject the imaging order"
* action[10].description = "The imaging order is received and persisted. It is accepted (O51 Task accepted) and the process continues, or rejected (O51 Task rejected) and the process stops."
* action[10].participant[+].type = #device
* action[10].participant[=].role.text = "Radiology (Order Filler, RIS)"
* action[10].trigger[+].type = #named-event
* action[10].trigger[=].name = "Imaging Order message (O19)"
* action[10].output[+].type = #ServiceRequest
* action[10].relatedAction[+].actionId = "order-tests"
* action[10].relatedAction[=].relationship = #after-end
* action[10].selectionBehavior = #exactly-one
* action[10].action[+].id = "accept-imaging-order-accepted"
* action[10].action[=].title = "Accept the imaging order"
* action[10].action[=].description = "The imaging order is accepted, and the process continues."
* action[10].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[10].action[=].code[=].text = "Task accepted"
* action[10].action[=].output[+].type = #Task
* action[10].action[+].id = "accept-imaging-order-rejected"
* action[10].action[=].title = "Reject the imaging order"
* action[10].action[=].description = "The imaging order is rejected, and the process stops."
* action[10].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[10].action[=].code[=].text = "Task rejected"
* action[10].action[=].output[+].type = #Task
* action[11].id = "accept-pathology-order"
* action[11].title = "Accept or reject the pathology order"
* action[11].description = "The pathology order is received and persisted. It is accepted (O51 Task accepted) and the process continues, or rejected (O51 Task rejected) and the process stops."
* action[11].participant[+].type = #device
* action[11].participant[=].role.text = "Pathology (Order Filler, LIMS)"
* action[11].trigger[+].type = #named-event
* action[11].trigger[=].name = "Laboratory Order message (O21)"
* action[11].output[+].type = #ServiceRequest
* action[11].relatedAction[+].actionId = "order-tests"
* action[11].relatedAction[=].relationship = #after-end
* action[11].selectionBehavior = #exactly-one
* action[11].action[+].id = "accept-pathology-order-accepted"
* action[11].action[=].title = "Accept the pathology order"
* action[11].action[=].description = "The pathology order is accepted, and the process continues."
* action[11].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[11].action[=].code[=].text = "Task accepted"
* action[11].action[=].output[+].type = #Task
* action[11].action[+].id = "accept-pathology-order-rejected"
* action[11].action[=].title = "Reject the pathology order"
* action[11].action[=].description = "The pathology order is rejected, and the process stops."
* action[11].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[11].action[=].code[=].text = "Task rejected"
* action[11].action[=].output[+].type = #Task
* action[12].id = "accept-genomic-order"
* action[12].title = "Accept or reject the genomic order"
* action[12].description = "The genomic order is received and persisted. It is accepted (O51 Task accepted) and the process continues, or rejected (O51 Task rejected) and the process stops."
* action[12].participant[+].type = #device
* action[12].participant[=].role.text = "Genomics (Order Filler, LIMS)"
* action[12].trigger[+].type = #named-event
* action[12].trigger[=].name = "Laboratory Order message (O21)"
* action[12].output[+].type = #ServiceRequest
* action[12].relatedAction[+].actionId = "order-tests"
* action[12].relatedAction[=].relationship = #after-end
* action[12].selectionBehavior = #exactly-one
* action[12].action[+].id = "accept-genomic-order-accepted"
* action[12].action[=].title = "Accept the genomic order"
* action[12].action[=].description = "The genomic order is accepted, and the process continues."
* action[12].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[12].action[=].code[=].text = "Task accepted"
* action[12].action[=].output[+].type = #Task
* action[12].action[+].id = "accept-genomic-order-rejected"
* action[12].action[=].title = "Reject the genomic order"
* action[12].action[=].description = "The genomic order is rejected, and the process stops."
* action[12].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[12].action[=].code[=].text = "Task rejected"
* action[12].action[=].output[+].type = #Task
* action[0].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[0].code[=].text = "Task created"
* action[0].output[+].type = #Task
* action[1].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[1].code[=].text = "Task completed"
* action[1].output[+].type = #Task
* action[2].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[2].code[=].text = "Task completed"
* action[2].output[+].type = #Task
* action[3].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[3].code[=].text = "Task completed"
* action[3].output[+].type = #Task
