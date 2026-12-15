Instance:   PathologyToGenomicsReflexLynch
InstanceOf: PlanDefinition
Title:      "Pathology to Genomics Reflex: Colorectal Cancer, Lynch Syndrome Screening (as-is)"
Usage:      #definition

* name = "PathologyToGenomicsReflexLynch"
* status = #draft
* experimental = false
* type = http://terminology.hl7.org/CodeSystem/plan-definition-type#workflow-definition "Workflow Definition"
* description = """
The as-is process for a genomic test that follows on from a pathology test, using Lynch syndrome
screening in colorectal cancer as the example. The clinician orders pathology on a biopsy or resection
(IHE LTW LAB-1). Pathology confirms the cancer and screens the tumour for mismatch repair (MMR)
deficiency. If the tumour is MMR deficient, pathology reflexes the tumour block to genomics for BRAF or
MLH1 promoter hypermethylation testing (IHE ILW LAB-35), and the genomic report comes back through
pathology (LAB-36, then LAB-3). If Lynch syndrome is still possible, the clinician orders a germline
test: a new order, not a reflex. Today the step from pathology to genomics is largely paper-based.
"""
* purpose = "A process model example: the steps of the pathology to genomics reflex, mapped to IHE LTW and ILW actors and transactions."
* relatedArtifact[+].type = #depends-on
* relatedArtifact[=].label = "Reflex Order"
* relatedArtifact[=].resource = Canonical(ReflexOrder)
* relatedArtifact[+].type = #documentation
* relatedArtifact[=].label = "Macmillan Genomics Toolkit: Colorectal"
* relatedArtifact[=].url = "https://www.macmillan.org.uk/healthcare-professionals/innovation-in-cancer-care/genomics-toolkit/colorectal"
* relatedArtifact[+].type = #documentation
* relatedArtifact[=].label = "NICE DG27: Molecular testing strategies for Lynch syndrome in people with colorectal cancer"
* relatedArtifact[=].url = "https://www.nice.org.uk/guidance/dg27"

* action[+].id = "lab-1"
* action[=].title = "Order pathology (LAB-1)"
* action[=].description = "The clinician orders pathology on a biopsy or resection, and the specimen is sent to pathology."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Clinician (Order Placer, Trust EPR)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Laboratory Order message (O21)"
* action[=].documentation[=].resource = Canonical(laboratory-order)

* action[+].id = "pathology-test"
* action[=].title = "Confirm cancer; MMR IHC / MSI"
* action[=].description = "Pathology confirms colorectal cancer and screens the tumour for mismatch repair deficiency, by immunohistochemistry (IHC) for the MMR proteins or microsatellite instability (MSI) testing."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Pathology (Order Filler, then Requestor)"
* action[=].relatedAction[+].actionId = "accept-order"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "lab-3-pathology"
* action[=].title = "Send the pathology report (LAB-3)"
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Pathology (Order Filler)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Laboratory Report message (R01)"
* action[=].documentation[=].resource = Canonical(unsolicited-observation)
* action[=].relatedAction[+].actionId = "pathology-test"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "pathology-report-received"
* action[=].title = "Pathology report received"
* action[=].description = "The clinician's EPR files the pathology report against the original order."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Clinician (Order Placer, Trust EPR)"
* action[=].relatedAction[+].actionId = "lab-3-pathology"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "lab-35"
* action[=].title = "Reflex order: BRAF / MLH1 methylation (LAB-35)"
* action[=].description = "If the tumour is MMR deficient, pathology, as Requestor, sends a reflex order to genomics, with the pathology report as a prior result so genomics can identify the original order placer."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Pathology (Requestor)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Reflex order message (O21)"
* action[=].documentation[=].resource = Canonical(laboratory-order)
* action[=].relatedAction[+].actionId = "lab-3-pathology"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "send-block"
* action[=].title = "Send the tumour block (S41)"
* action[=].description = "The tumour block is sent from pathology to genomics: no new specimen is collected."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Pathology (Requestor)"
* action[=].relatedAction[+].actionId = "lab-35"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "genomic-test"
* action[=].title = "BRAF / MLH1 methylation"
* action[=].description = "Genomics tests the tumour block: BRAF in MLH1-deficient cancers, and MLH1 promoter hypermethylation in BRAF-negative cancers, to separate inherited Lynch syndrome from a change found only in the tumour."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Genomics (Subcontractor)"
* action[=].relatedAction[+].actionId = "accept-reflex-order"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "lab-36"
* action[=].title = "Genomic report (LAB-36)"
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Genomics (Subcontractor)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Report message (R01)"
* action[=].documentation[=].resource = Canonical(unsolicited-observation)
* action[=].relatedAction[+].actionId = "genomic-test"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "lab-3-genomic"
* action[=].title = "Send the genomic report (LAB-3)"
* action[=].description = "Pathology passes the genomic report on to the clinician. Whether genomics should also report to the clinician directly is an open question."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Pathology (Requestor)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Laboratory Report message (R01)"
* action[=].documentation[=].resource = Canonical(unsolicited-observation)
* action[=].relatedAction[+].actionId = "lab-36"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "genomic-report-received"
* action[=].title = "Genomic report received"
* action[=].description = "The clinician's EPR receives a genomic report for an order it did not place, and files it against the original pathology order."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Clinician (Order Placer, Trust EPR)"
* action[=].relatedAction[+].actionId = "lab-3-genomic"
* action[=].relatedAction[=].relationship = #after-end
* action[=].relatedAction[+].actionId = "pathology-report-received"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "germline-referral"
* action[=].title = "Germline test R210, if Lynch still possible"
* action[=].description = "If Lynch syndrome is still possible, the clinician orders a germline test (R210, Inherited MMR deficiency), with consent and a blood sample: a new order, not a reflex."
* action[=].requiredBehavior = #could
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Clinician (Order Placer, Trust EPR)"
* action[=].relatedAction[+].actionId = "genomic-report-received"
* action[=].relatedAction[=].relationship = #after-end

// Signals and messages (Chapter 9). A signal an action emits is its HL7 Table 0003 specimen event
// (action.code), with the resource it changes (action.output). A message an action sends is the
// MessageDefinition it depends on. A named-event trigger is what an action waits for: a signal, or a
// message named by its MessageDefinition label. Both ends keep a copy in their own repository: the
// sender and the receiver of an order (LAB-1, LAB-35) persist the Order, and the laboratory that
// creates a report persists it, as does the receiver of a report (LAB-3, LAB-36). This is
// action.output ServiceRequest (the Order) or DiagnosticReport (the Report)
* action[3].trigger[+].type = #named-event
* action[3].trigger[=].name = "Laboratory Report message (R01)"
* action[3].output[+].type = #DiagnosticReport
* action[5].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#S41
* action[5].code[=].text = "Specimen departed"
* action[5].output[+].type = #Task
* action[8].trigger[+].type = #named-event
* action[8].trigger[=].name = "Report message (R01)"
* action[8].output[+].type = #DiagnosticReport
* action[9].trigger[+].type = #named-event
* action[9].trigger[=].name = "Laboratory Report message (R01)"
* action[9].output[+].type = #DiagnosticReport
* action[0].output[+].type = #ServiceRequest
* action[2].output[+].type = #DiagnosticReport
* action[4].output[+].type = #ServiceRequest
* action[7].output[+].type = #DiagnosticReport

// O51 Task status signals: created when the order is placed, accepted or rejected when it is
// received (a choice: rejected stops the process), completed when the whole order is complete (the
// final report; an order may have several reports)
* action[11].id = "accept-order"
* action[11].title = "Accept or reject the order"
* action[11].description = "The order is received and persisted. It is accepted (O51 Task accepted) and the process continues, or rejected (O51 Task rejected) and the process stops."
* action[11].participant[+].type = #device
* action[11].participant[=].role.text = "Pathology (Order Filler)"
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
* action[12].id = "accept-reflex-order"
* action[12].title = "Accept or reject the reflex order"
* action[12].description = "The reflex order is received and persisted. It is accepted (O51 Task accepted) and the process continues, or rejected (O51 Task rejected) and the process stops."
* action[12].participant[+].type = #device
* action[12].participant[=].role.text = "Genomics (Subcontractor)"
* action[12].trigger[+].type = #named-event
* action[12].trigger[=].name = "Reflex order message (O21)"
* action[12].output[+].type = #ServiceRequest
* action[12].relatedAction[+].actionId = "send-block"
* action[12].relatedAction[=].relationship = #after-end
* action[12].selectionBehavior = #exactly-one
* action[12].action[+].id = "accept-reflex-order-accepted"
* action[12].action[=].title = "Accept the reflex order"
* action[12].action[=].description = "The reflex order is accepted, and the process continues."
* action[12].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[12].action[=].code[=].text = "Task accepted"
* action[12].action[=].output[+].type = #Task
* action[12].action[+].id = "accept-reflex-order-rejected"
* action[12].action[=].title = "Reject the reflex order"
* action[12].action[=].description = "The reflex order is rejected, and the process stops."
* action[12].action[=].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[12].action[=].code[=].text = "Task rejected"
* action[12].action[=].output[+].type = #Task
* action[0].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[0].code[=].text = "Task created"
* action[0].output[+].type = #Task
* action[4].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[4].code[=].text = "Task created"
* action[4].output[+].type = #Task
* action[7].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[7].code[=].text = "Task completed"
* action[7].output[+].type = #Task
* action[8].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[8].code[=].text = "Task completed"
* action[8].output[+].type = #Task
