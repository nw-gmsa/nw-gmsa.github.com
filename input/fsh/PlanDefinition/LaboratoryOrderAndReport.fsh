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
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Acknowledgement"
* action[=].documentation[=].resource = Canonical(acknowledgement)
* action[=].relatedAction[+].actionId = "lab-1"
* action[=].relatedAction[=].relationship = #after-start

// 3. The laboratory performs the test
* action[+].id = "perform-test"
* action[=].title = "Perform the test"
* action[=].description = "The laboratory receives the specimen and performs the test."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Order Filler (laboratory LIMS)"
* action[=].relatedAction[+].actionId = "accept-order"
* action[=].relatedAction[=].relationship = #after-end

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
